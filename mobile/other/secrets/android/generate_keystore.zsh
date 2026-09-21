#!/bin/zsh

# cSpell: ignore keytool storepass keypass keyalg keysize genkeypair
set -e
source "${0:A:h:h:h:h:h}/scripts/script_lib.zsh"

print_usage() {
    print_bold "" 
    print_bold "Generate keystore for the Android project"
    print_bold "Usage: zsh generate_keystore.zsh OPTION1=VALUE1 OPTION2=VALUE2 ..." 
    print_bold "" 
    print_bold "Options:"
    print_bold "    --flavor: the flavor"
    print_bold "" 
}

parse_args $@
load_required_arg flavor

typeset -r dest_folder="${0:A:h}/keystores"
typeset -r file_name="${flavor}.keystore"
typeset -r keys_store_path="${dest_folder}/${file_name}"
typeset -r keys_store_prop_path="${dest_folder}/${file_name}.properties"

ensure_file_does_not_exist "$keys_store_path"
ensure_file_does_not_exist "$keys_store_prop_path"
mkdir -p "$dest_folder"

PASSWD=$(generate_password)
ALIAS="${flavor}ReleaseKey"

print_header "Generating keystore for <$flavor> flavor at <$keys_store_path>..."

if [[ "$flavor" != "prod" ]]; then
  suffix=" (${(C)flavor})"
else
  suffix=""
fi

echo y | keytool -genkeypair \
  -dname "CN=MK Template App${suffix},OU=Mobile Development,O=Murad Kakabaev,C=US" \
  -alias $ALIAS \
  -keypass $PASSWD \
  -keystore "$keys_store_path" \
  -keyalg RSA \
  -keysize 2048 \
  -storepass $PASSWD \
  -validity 20000

cat <<EOF > $keys_store_prop_path
storeFile=$file_name
storePassword=$PASSWD
keyAlias=$ALIAS
keyPassword=$PASSWD
EOF

print_bold "Keystore generated successfully"
