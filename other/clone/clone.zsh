#!/bin/zsh

source "${0:A:h}/lib/utils.zsh"

create_output_directory
copy_project_files
renaming_files
patch_files
