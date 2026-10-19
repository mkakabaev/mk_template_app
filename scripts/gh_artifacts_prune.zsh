#!/bin/zsh

# Delete every Actions artifact in the current repo except the newest.

source "${0:A:h}/script_lib.zsh"

typeset -r repo="$(github_repo)"

typeset -a rows
rows=("${(@f)$(gh api --paginate "repos/${repo}/actions/artifacts" \
  --jq '.artifacts[] | [.created_at, .id, .name] | @tsv')}")

if [[ ${#rows} -eq 0 || -z ${rows[1]} ]]; then
  print "No artifacts."
  exit 0
fi

# ISO-8601 created_at sorts lexicographically; newest first.
typeset -a sorted
sorted=("${(@f)$(print -l -- "${rows[@]}" | sort -r)}")

typeset keep="${sorted[1]}"
typeset keep_rest="${keep#*$'\t'}"
print "Keeping ${keep_rest#*$'\t'} (${keep_rest%%$'\t'*})"

if [[ ${#sorted} -eq 1 ]]; then
  exit 0
fi

typeset i row rest id name
for (( i = 2; i <= ${#sorted}; i++ )); do
  row="${sorted[i]}"
  rest="${row#*$'\t'}"
  id="${rest%%$'\t'*}"
  name="${rest#*$'\t'}"
  print "Deleting ${name} (${id})"
  gh api --method DELETE "repos/${repo}/actions/artifacts/${id}" --silent
done
