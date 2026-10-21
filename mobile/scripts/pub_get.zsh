#!/bin/zsh

set -euo pipefail
source "${0:A:h:h:h}/scripts/script_lib.zsh"

typeset -a dart_cmd
if command -v fvm >/dev/null 2>&1; then
    dart_cmd=(fvm dart)
else
    dart_cmd=(dart)
fi

# Run from mobile/ so FVM resolves mobile/.fvmrc.
# Workspace members resolve together; image_processor and platform_monitor stay outside.
cd "$mobile_directory"

print_header "mobile (workspace)"
"${dart_cmd[@]}" pub get

print_header "packages/image_processor"
"${dart_cmd[@]}" pub get -C packages/image_processor

print_header "packages/platform_monitor"
"${dart_cmd[@]}" pub get -C packages/platform_monitor

print_header "Done"
