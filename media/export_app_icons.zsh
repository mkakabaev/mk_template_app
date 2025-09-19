#!/bin/zsh

# cSpell: disable
# set -x
set -e

SKETCHTOOL="$(mdfind kMDItemCFBundleIdentifier=='com.bohemiancoding.sketch3' | head -n 1)/Contents/MacOS/sketchtool"
SRC_FILE="${0:A:h}/assets/mk_template_app.sketch"
ASSETS_ROOT="${0:A:h:h}/app/assets"

ASSET_NAMES=(
  app_icon_ios
  app_icon_ios_dark
  app_icon_ios_tinted
  app_icon_android_legacy
  app_icon_android_mono
  app_icon_android_adaptive
)

FLAVORS=(prod stage dev)

for flavor in $FLAVORS; do
  print -P "\n%B%F{cyan}Exporting <$flavor> flavor...%f%b"
 
  ITEMS=$(printf "%s," ${ASSET_NAMES/%/_${flavor}})
  ITEMS=${ITEMS%,}  # Remove trailing comma

  "$SKETCHTOOL" export artboards "$SRC_FILE" --output="$ASSETS_ROOT/app_icons/$flavor" --items=$ITEMS
done

print -P "\n%B%F{green}Done. Do not forget to run task <Build App Icons>%f%b"

