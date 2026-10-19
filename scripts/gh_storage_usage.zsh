#!/bin/zsh

# List GitHub Actions artifacts and caches for the current repo and sum their sizes.

source "${0:A:h}/script_lib.zsh"

typeset -r repo="$(github_repo)"

_print_sizes() {
  awk '{s+=$1; printf "%10.1f KB  %s\n", $1/1024, substr($0, index($0,$2))}
       END {printf "\ntotal %.2f MB\n", s/1024/1024}'
}

print_header "Artifacts"
gh api --paginate "repos/${repo}/actions/artifacts" \
  --jq '.artifacts[] | [.size_in_bytes, .name, .created_at] | @tsv' \
| _print_sizes

print_header "Caches"
gh api --paginate "repos/${repo}/actions/caches" \
  --jq '.actions_caches[] | [.size_in_bytes, .key, .created_at] | @tsv' \
| _print_sizes
