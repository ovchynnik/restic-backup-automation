#!/usr/bin/env bash
set -Eeuo pipefail
usage() { echo 'Usage: restore-restic.sh --list [--tag TAG] | --destination NEW_DIR [--snapshot ID] [--tag TAG] [--include PATTERN] [--mysql]'; }
list=0; tag=; snapshot=latest; dest=; include=; mysql=0
while (($#)); do
  case $1 in
    -h|--help) usage; exit 0;;
    -l|--list) list=1; shift;;
    -m|--mysql) mysql=1; shift;;
    -t|--tag|-s|--snapshot|-d|--destination|-i|--include|-p|--path)
      [[ $# -ge 2 && -n $2 && $2 != --* ]] || { usage >&2; exit 2; }
      case $1 in -t|--tag) tag=$2;; -s|--snapshot) snapshot=$2;; -d|--destination) dest=$2;; *) include=$2;; esac; shift 2;;
    *) usage >&2; exit 2;;
  esac
done
: "${RESTIC_REPOSITORY:?Set repository}"
args=(); [[ -z $tag ]] || args+=(--tag "$tag")
if ((list)); then exec restic snapshots "${args[@]}"; fi
[[ -n $dest && ! -e $dest && ! -L $dest ]] || { echo 'Choose a new restore directory' >&2; exit 2; }
[[ $snapshot == latest || $snapshot =~ ^[a-fA-F0-9]{8,64}$ ]] || exit 2
if ((mysql)); then args=(--tag mysql-jiradb-dc); include='*/jirasql-dump.sql'; fi
[[ -z $include ]] || args+=(--include "$include")
umask 077
mkdir -m 700 -- "$dest"
restic restore "$snapshot" --target "$dest" "${args[@]}"
echo 'Restore complete. Review recovered files. Database import is a separate manual operation.'
