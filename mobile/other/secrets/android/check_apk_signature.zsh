#!/bin/zsh

# cSpell: ignore keytool storepass apksigner
set -e
source "${0:A:h:h:h:h:h}/scripts/script_lib.zsh"

print_usage() {
    print_bold "" 
    print_bold "Check APK signature"
    print_bold "Usage: zsh check_apk_signature.zsh OPTION1=VALUE1 OPTION2=VALUE2 ..." 
    print_bold "" 
    print_bold "Options:"
    print_bold "    --apk: path to the APK file"
    print_bold "" 
}

parse_args $@
load_required_arg apk

build_tools_dir=~/Library/Android/sdk/build-tools
max_version=$(ls "$build_tools_dir" | sort -V | tail -n1)
print_bold "Build-tools version: $max_version"
print_bold ""

# add -v or --print-certs-pem if need more info
"${build_tools_dir}/${max_version}/apksigner" verify --print-certs "$apk" 2>&1 | \
   grep -Ev '^WARNING: META-INF/.*not protected by signature'
