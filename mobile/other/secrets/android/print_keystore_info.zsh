#!/bin/zsh

# cSpell: ignore keytool storepass
set -e
source "${0:A:h:h:h:h:h}/scripts/script_lib.zsh"

print_usage() {
    print_bold "" 
    print_bold "Generate keystore for the Android project"
    print_bold "Usage: zsh print_keystore_info.zsh OPTION1=VALUE1 OPTION2=VALUE2 ..." 
    print_bold "" 
    print_bold "Options:"
    print_bold "    --flavor: the flavor"
    print_bold "" 
}

parse_args $@
load_required_arg flavor

typeset -r dest_folder="${0:A:h}/keystores"
typeset -r keys_store_prop_path="${dest_folder}/${flavor}.keystore.properties"

if [[ ! -f "$keys_store_prop_path" ]]; then
    die "Properties file not found: $keys_store_prop_path"
fi

# Function to read a value for a given key from the properties file
get_prop_value() {
    local key="$1"
    grep -E "^${key}=" "$keys_store_prop_path" | head -n1 | cut -d'=' -f2-
}

storeFile=$(get_prop_value "storeFile")
storePassword=$(get_prop_value "storePassword")
keyAlias=$(get_prop_value "keyAlias")

keytool -list -v -keystore "${dest_folder}/${storeFile}" -storepass "$storePassword" -alias "$keyAlias"

print_header "Do not forget: the actual Production SHA is obtained from GP Console."




