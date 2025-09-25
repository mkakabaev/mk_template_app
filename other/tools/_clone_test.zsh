#!/bin/zsh

# This is in .ignored!

DEST_DIR=/Users/murad/Desktop/333/TP

rm -rf "$DEST_DIR"

zsh "${0:A:h}/clone.zsh" \
  --project_name=test_project \
  --output="$DEST_DIR" \
  --app_name='My Project' \
  --bundle_id=com.bbb.ccc.the_app \
  --ios_team=123SCLWX5B849