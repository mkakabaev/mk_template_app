#!/bin/zsh

# Formats every hand-written Dart file under mobile/.
# Usage: format.zsh          rewrite files in place
#        format.zsh --check  exit 1 if any file is not formatted (CI)

set -euo pipefail
source "${0:A:h:h:h}/scripts/script_lib.zsh"

typeset -a format_flags=()
for arg in "$@"; do
  case "$arg" in
    --check)
      format_flags+=(--set-exit-if-changed --output=none)
      ;;
    *)
      die "Unknown argument: '$arg'. Supported: --check"
      ;;
  esac
done

typeset -a dart_files=()

while IFS= read -r -d $'\0' file; do
  relative_path="${file#"$mobile_directory"/}"

  case "$relative_path" in
    */generated/*                                        | \
    *.g.dart | *.gen.dart | *.graphql.dart | *_generated.dart | \
    *.freezed.dart | *.mocks.dart | \
    */injectable.config.dart | */injectable.module.dart)
      continue
      ;;
  esac

  dart_files+=("$file")
done < <(
  find "$mobile_directory" \
    \( -type d \( -name .dart_tool -o -name build -o -name .github-runner \) -prune \) -o \
    \( -type f -name '*.dart' -print0 \)
)

if (( ${#dart_files[@]} == 0 )); then
  die "No non-generated Dart files found"
fi

if (( ${#format_flags[@]} > 0 )); then
  print_header "Checking formatting of ${#dart_files[@]} Dart files..."
else
  print_header "Formatting ${#dart_files[@]} Dart files..."
fi

# Explicit line length: CI runs this without pub get, so package:analysis_options
# (formatter.page_width: 120) is not resolvable and dart format would default to 80.
typeset -a format_args=(--line-length=120 "${format_flags[@]}")

# Run from mobile/ so FVM resolves mobile/.fvmrc (workspace root).
cd "$mobile_directory"
if command -v fvm >/dev/null 2>&1; then
  fvm dart format "${format_args[@]}" "${dart_files[@]}"
else
  dart format "${format_args[@]}" "${dart_files[@]}"
fi
