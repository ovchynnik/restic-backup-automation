#!/usr/bin/env bash
set -Eeuo pipefail
[[ ${1:-} == --help ]] && { echo 'Usage: restic-diff.sh TAG (compare the latest two snapshots for the tag)'; exit 0; }
[[ $# == 1 && -n $1 ]] || exit 2
: "${RESTIC_REPOSITORY:?Set repository}"
json=$(restic snapshots --tag "$1" --json)
ids=$(jq -r 'sort_by(.time) | .[-2:][] | .id' <<< "$json")
mapfile -t snapshots <<< "$ids"
[[ ${#snapshots[@]} == 2 && -n ${snapshots[0]} && -n ${snapshots[1]} ]] || { echo 'Need two snapshots'; exit 1; }
exec restic diff "${snapshots[0]}" "${snapshots[1]}"
