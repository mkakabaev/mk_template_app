#!/bin/zsh

# Regenerates native splash from mobile/app/pubspec.yaml, then patches the iOS
# LaunchScreen storyboard so the root view uses systemBackgroundColor.
# flutter_native_splash hardcodes white, which flashes in dark mode.

set -euo pipefail
source "${0:A:h:h:h}/scripts/script_lib.zsh"

typeset -a dart_cmd
if command -v fvm >/dev/null 2>&1; then
  dart_cmd=(fvm dart)
else
  dart_cmd=(dart)
fi

typeset -r storyboard="$app_directory/ios/Runner/Base.lproj/LaunchScreen.storyboard"

print_header "Generating native splash..."
cd "$app_directory"
"${dart_cmd[@]}" run flutter_native_splash:create

[[ -f "$storyboard" ]] || die "LaunchScreen.storyboard not found: $storyboard"

print_header "Patching iOS LaunchScreen backgroundColor → systemBackgroundColor"
# Escape / for patch_file's sed s/// delimiter (both strings end in />).
patch_file "$storyboard" \
  '<color key="backgroundColor" red="1" green="1" blue="1" alpha="1" colorSpace="custom" customColorSpace="sRGB"\/>' \
  '<color key="backgroundColor" systemColor="systemBackgroundColor"\/>'

if ! grep -q 'systemColor="systemBackgroundColor"' "$storyboard"; then
  die "Failed to patch $storyboard (white backgroundColor not found or already patched differently)"
fi

print_header "Done"
