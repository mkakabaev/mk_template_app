# cSpell: ignore xcuserdata xcconfig SCLWX5B849 podspec 

set -e
source "${0:A:h:h:h}/tools/script_lib.zsh"

typeset -r old_app_name="MK Template App"
typeset -r old_project_name="mk_template_app"
typeset -r old_bundle_id="com.kakabaev.mk_template_app"
typeset -r old_ios_team="SCLWX5B849"
typeset -r arrow=">>"

check_project_name() {
    if [[ ! $project_name =~ ^[a-z][a-z0-9_]*[a-z0-9]$ ]]; then
        die "Project name must be a valid snake_case string and at least 2 characters long"
    fi
    if [[ $project_name =~ "__" ]]; then
        die "Project name should not contain two consecutive underscores"
    fi
}

parse_bundle_id() {
    # typeset -g domain_parts=(${(s:.:)domain})
    typeset -g bundle_id_parts=(${(s:.:)bundle_id})
    # local count="${#domain_parts[@]}"
    # typeset -g domain_parts_count=count
    # if [[ $count -lt 3 ]]; then
    #     die "Domain must be in the format of c1.c2...cN"
    # fi

    # typeset -g reversed_domain_parts=("${(@Oa)domain_parts}")
    # typeset -g reversed_domain3_parts_1="${rdp[1]}"
    # typeset -g reversed_domain3_parts_2="${(j:/:)rdp[2,$((count-1))]}"
    # typeset -g reversed_domain3_parts_3="${rdp[$count]}"

    # print "reversed_domain3_parts | $reversed_domain3_parts_1.$reversed_domain3_parts_2.$reversed_domain3_parts_3"

    # Get first and last component of the domain
    # local first_component="${domain_parts[1]}"
    # local last_component="${domain_parts[$domain_parts_count]}"
    # print "first   | $first_component"
    # print "last    | $last_component"
    
    # # Get the middle components (excluding first and last)
    # # local middle_components=("${domain_parts[@]:1:domain_parts_count-2}")
    # middle_components=("${domain_parts[2,$((domain_parts_count-1))]}")

    # local joined_middle="${(j:.:)middle_components}"
    # print "joined_middle | $joined_middle"

    # print "direct   | $domain_parts"
    # print "reversed | $reversed_domain_parts"
}


make_output_path() {
    make_path "$output_directory" $@
}

# ------------------------------------------------------------------------------------------------
# Parse args
# ------------------------------------------------------------------------------------------------

print_usage() {
    print_bold "" 
    print_bold "Clone existing project to new directory"
    print_bold "Usage: zsh clone.zsh OPTION1=VALUE1 OPTION2=VALUE2 ..." 
    print_bold "" 
    print_bold "Options:"
    print_bold "    --project_name: the name of the new project"
    print_bold "    --output_directory: the directory to clone the project to"
    print_bold "    --app_name: the name of the new app"
    print_bold "    --bundle_id: the base bundle id for the new app, like com.domain.app"
    print_bold "    --ios_team: the iOS team id for the new app"
    print_bold "" 
}

parse_args $@

print_var root_directory

load_required_arg output_directory
load_required_arg project_name
load_required_arg app_name
load_required_arg bundle_id
load_required_arg ios_team
check_project_name
parse_bundle_id

# ------------------------------------------------------------------------------------------------
# Create the output directory, check if it is empty
# ------------------------------------------------------------------------------------------------

create_output_directory() {
    print_header "Creating output directory..."
    create_destination_directory "$output_directory"
}

# ------------------------------------------------------------------------------------------------
# Copy the project files to the output directory
# ------------------------------------------------------------------------------------------------

copy_project_files() {
    typeset -r source_dir="${root_directory}"
    typeset -r ignore_file_path=$(mktemp)
cat <<EOF > "$ignore_file_path"

.DS_Store
.dart_tool/
.git
.flutter-plugins
.flutter-plugins-dependencies
*.iml
*.ipr
*.iws
.idea/
app/build/
app/ios/Pods/
app/ios/.symlinks/
app/ios/Flutter/flutter_export_environment.sh
app/ios/Flutter/ephemeral
app/ios/Flutter/Generated.sh
app/ios/Flutter/Generated.xcconfig
app/ios/Flutter.podspec
app/ios/Runner/GeneratedPluginRegistrant.*
app/ios/Runner.xcworkspace/xcuserdata
app/android/.gradle/
app/android/capture/
app/android/.kotlin/
app/android/local.properties
app/android/**/gradle-wrapper.jar
app/android/**/GeneratedPluginRegistrant.java
app/android/.cxx/
other/────────── TA
other/clone
other/secrets/android/keystores

EOF

    # echo "Copying project files to $output_directory, ignore file: $ignore_file"
    print_header "Copying project files from $source_dir to $output_directory..."
    rsync -a --exclude-from="$ignore_file_path" "$source_dir/" "$output_directory" || die "Failed to copy project files"
    rm "$ignore_file_path"
}

# ------------------------------------------------------------------------------------------------
# Renaming the project files
# ------------------------------------------------------------------------------------------------

delete_file() {
    local rel_path="$1"
    local src_path=$(make_output_path "" "$rel_path")
    rm -r "$src_path" || die "Failed to delete file $src_path"
}

rename_file() {
    local rel_path="$1"
    local src_file="$2"
    local dst_file="$3"

    local s=$(make_path "$rel_path" "$src_file")
    local d=$(make_path "$rel_path" "$dst_file")

    local src_path=$(make_output_path "$s")
    local dst_path=$(make_output_path "$d")

    if [[ ! -e "$src_path" ]]; then
        die "The source $src_path does not exist"
    fi

    print "  • $s $arrow $d"  
    if [[ "$src_path" != "$dst_path" ]]; then
        # use rsync as it creates intermediate directories if needed
        # beware: --remove-source-files only removes regular files, not directories.
        # mv "$src_path" "$dst_path" || die "Failed to rename file"
        rsync -a --remove-source-files "$src_path" "$dst_path" || die "Failed to rename or move file"
    fi
}

renaming_files() {
    print_header "Renaming files..."

    rename_file "" "${old_app_name}.code-workspace" "$app_name.code-workspace"
    rename_file "media/assets" "${old_project_name}.sketch" "$project_name.sketch"

    # android domain. pretty specific moving 
    rename_file "app/android/app/src/main/kotlin" "com/kakabaev/$old_project_name/" "${(j:/:)bundle_id_parts}"
    delete_file "app/android/app/src/main/kotlin/com/kakabaev/$old_project_name/"
    delete_file "app/android/app/src/main/kotlin/com/kakabaev"

    # check if we renamed all
    if find "$output_directory" \( -iname '*template*' -o -iname '*mk*'  \) | grep . ; then
        die "Found at least one non-renamed file or directory ^"
    fi
}

# ------------------------------------------------------------------------------------------------
# Patching the project files
# ------------------------------------------------------------------------------------------------

_patch_files() {
    local old_string="$1"
    local new_string="$2"

    if [[ "$old_string" == "$new_string" ]]; then
        print "  • $old_string $arrow skipped (no change)"  
        return
    fi

    print "  • $old_string $arrow $new_string"  

    # Use ZSH's globbing and parameter expansion for better file handling
    for file in ${output_directory}/**/*(D.); do
        if [[ -f "$file" ]] && grep -q "$old_string" "$file" 2>/dev/null; then
            print "    • $file"
            patch_file "$file" "$old_string" "$new_string"
        fi
    done
}

patch_files() {
    print_header "Patching files..."
 
    # order is important!
    _patch_files "$old_bundle_id" "$bundle_id"
    _patch_files "$old_app_name" "$app_name"
    _patch_files "$old_project_name" "$project_name"
    _patch_files "$old_ios_team" "$ios_team"
}
