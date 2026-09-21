#!/bin/zsh

# cSpell: ignore xcuserdata xcconfig SCLWX5B849 podspec pycache

set -e
source "${0:A:h}/script_lib.zsh"

typeset -r old_app_name="MK Template App"
typeset -r old_project_name="mk_template_app"
typeset -r old_bundle_id="com.kakabaev.mk_template_app"
typeset -r old_ios_team="SCLWX5B849"
typeset -r arrow=">>"

_make_output_path() {
    make_path "$output_directory" $@
}

# ------------------------------------------------------------------------------------------------
# Create the output directory, check if it is empty
# ------------------------------------------------------------------------------------------------

create_output_directory() {
    print_header "Creating output directory to $output_directory..."
    create_destination_directory "$output_directory"
}

# ------------------------------------------------------------------------------------------------
# Copy the project files to the output directory
# ------------------------------------------------------------------------------------------------

copy_project_files() {
    typeset -r source_dir="${repo_directory}"
    typeset -r ignore_file_path=$(mktemp)
cat <<EOF > "$ignore_file_path"

.DS_Store
.dart_tool/
.git
.ci/
.flutter-plugins
.flutter-plugins-dependencies
*.iml
*.ipr
*.iws
*.pyc
__pycache__/
.idea/
.venv/
*.egg-info/
.pytest_cache/
backend/data/*.sqlite
backend/data/*.db
backend/data/*.db-journal
backend/data/*.db-wal
backend/data/*.db-shm
backend/.env
mobile/app/build/
mobile/**/build/
mobile/app/ios/Pods/
mobile/app/ios/.symlinks/
mobile/app/ios/Flutter/flutter_export_environment.sh
mobile/app/ios/Flutter/ephemeral
mobile/app/ios/Flutter/Generated.sh
mobile/app/ios/Flutter/Generated.xcconfig
mobile/app/ios/Flutter.podspec
mobile/app/ios/Runner/GeneratedPluginRegistrant.*
mobile/app/ios/Runner.xcworkspace/xcuserdata
mobile/app/android/.gradle/
mobile/app/pubspec_overrides.yaml
mobile/**/.gradle/
mobile/app/android/capture/
mobile/app/android/.kotlin/
mobile/app/android/local.properties
mobile/app/android/**/gradle-wrapper.jar
mobile/app/android/**/GeneratedPluginRegistrant.java
mobile/app/android/.cxx/
mobile/other/secrets/android/keystores
mobile/other/secrets/firebase/distribution_token.txt
mobile/other/secrets/firebase/*.json
mobile/builds/out
mobile/builds/release_notes
scripts/_clone_test.zsh
scripts/clone.zsh

EOF

    # echo "Copying project files to $output_directory, ignore file: $ignore_file"
    print_header "Copying project files from $source_dir"
    rsync -a --exclude-from="$ignore_file_path" "$source_dir/" "$output_directory" || die "Failed to copy project files"
    rm "$ignore_file_path"
}

# ------------------------------------------------------------------------------------------------
# Renaming the project files
# ------------------------------------------------------------------------------------------------

_delete_file() {
    local rel_path="$1"
    local src_path=$(_make_output_path "" "$rel_path")
    rm -r "$src_path" || die "Failed to delete file $src_path"
}

_rename_file() {
    local rel_path="$1"
    local src_file="$2"
    local dst_file="$3"

    local s=$(make_path "$rel_path" "$src_file")
    local d=$(make_path "$rel_path" "$dst_file")

    local src_path=$(_make_output_path "$s")
    local dst_path=$(_make_output_path "$d")

    if [[ ! -e "$src_path" ]]; then
        die "The source $src_path does not exist"
    fi

    print "  • $s $arrow $d"  
    if [[ "$src_path" != "$dst_path" ]]; then
        # use rsync as it creates intermediate directories if needed
        # beware: --remove-source-files only removes regular files, not directories.
        # mv "$src_path" "$dst_path" || die "Failed to rename file"
        rsync -a --remove-source-files "$src_path" "$dst_path" || die "Failed to rename or move file"

        # Delete the source path if it still exists (e.g., if it's a directory left after rsync)
        if [[ -e "$src_path" ]]; then
            rm -rf "$src_path" || die "Failed to delete source $src_path after renaming"
        fi
    fi
}

renaming_files() {
    print_header "Renaming files..."

    _rename_file "" "${old_app_name}.code-workspace" "$app_name.code-workspace"
    _rename_file "mobile/other/media" "${old_project_name}.sketch" "$project_name.sketch"

    # android domain. pretty specific moving
    local kotlin_roots=(
        "mobile/app/android/app/src/main/kotlin"
        "mobile/packages/image_processor/example/android/app/src/main/kotlin"
        "mobile/packages/platform_monitor/android/src/main/kotlin"
        "mobile/packages/platform_monitor/android/src/test/kotlin"
        "mobile/packages/platform_monitor/example/android/app/src/main/kotlin"
    )
    for kotlin_root in "${kotlin_roots[@]}"; do
        _rename_file "$kotlin_root" "com/kakabaev/$old_project_name/" "${(j:/:)bundle_id_parts}"
        _delete_file "$kotlin_root/com/kakabaev"
    done

    # check if we renamed all template identity leftovers
    if find "$output_directory" \( -iname "*${old_project_name}*" -o -iname "*${old_app_name}*" \) | grep . ; then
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

# ------------------------------------------------------------------------------------------------
# Add placeholder
# ------------------------------------------------------------------------------------------------

_add_placeholder() {
    local dst_file="$1"
    local text="$2"

    print "  • $dst_file"

    local dst_path=$(_make_output_path "$dst_file")
    mkdir -p "${dst_path:h}" || die "Failed to create directory for $dst_path"
    print -- "$text" > "$dst_path" || die "Failed to write placeholder to $dst_path"
}

add_placeholders() {
    print_header "Adding placeholders..."

    _add_placeholder "mobile/other/secrets/firebase/distribution_token.txt" "{ PUT FB TOKEN HERE}"
}

# ------------------------------------------------------------------------------------------------
# Parse args
# ------------------------------------------------------------------------------------------------

_check_project_name() {
    if [[ ! $project_name =~ ^[a-z][a-z0-9_]*[a-z0-9]$ ]]; then
        die "Project name must be a valid snake_case string and at least 2 characters long"
    fi
    if [[ $project_name =~ "__" ]]; then
        die "Project name should not contain two consecutive underscores"
    fi
}

_parse_bundle_id() {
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

print_usage() {
    print_bold "" 
    print_bold "Clone existing project to new directory"
    print_bold "Usage: zsh clone.zsh OPTION1=VALUE1 OPTION2=VALUE2 ..." 
    print_bold "" 
    print_bold "Options:"
    print_bold "    --project_name: the name of the new project"
    print_bold "    --output: the directory to clone the project to"
    print_bold "    --app_name: the name of the new app"
    print_bold "    --bundle_id: the base bundle id for the new app, like com.domain.app"
    print_bold "    --ios_team: the iOS team id for the new app"
    print_bold "" 
}

parse_args $@

print_var repo_directory
print_var mobile_directory
load_required_arg output output_directory
load_required_arg project_name
load_required_arg app_name
load_required_arg bundle_id
load_required_arg ios_team
_check_project_name
_parse_bundle_id

# ------------------------------------------------------------------------------------------------
# Main
# ------------------------------------------------------------------------------------------------

create_output_directory
copy_project_files
renaming_files
patch_files
add_placeholders
zsh "$output_directory/mobile/scripts/pub_get.zsh"