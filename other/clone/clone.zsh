#!/bin/zsh

# ------------------------------------------------------------------------------------------------
# The script clone the project into a new one with a different name
# ------------------------------------------------------------------------------------------------

source "${0:A:h}/lib/utils.zsh"

create_output_directory
copy_project_files
renaming_files
patch_files
