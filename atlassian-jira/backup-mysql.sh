#!/usr/bin/env bash
set -Eeuo pipefail
[[ ${1:-} == --help ]] && { echo 'Usage: backup-mysql.sh (requires RESTIC_REPOSITORY, MYSQL_DEFAULTS_FILE, MYSQL_DB)'; exit 0; }
: "${RESTIC_REPOSITORY:?Set repository}" "${MYSQL_DEFAULTS_FILE:?Set path to private MySQL option file}" "${MYSQL_DB:?Set database name}"
[[ -f $MYSQL_DEFAULTS_FILE && -r $MYSQL_DEFAULTS_FILE ]] || exit 1
[[ $(stat -c %a "$MYSQL_DEFAULTS_FILE") =~ ^[46]00$ ]] || { echo 'MySQL config must have mode 400 or 600' >&2; exit 1; }
[[ $MYSQL_DB =~ ^[a-zA-Z0-9_]+$ ]] || exit 2
exec restic backup --stdin-from-command --stdin-filename jirasql-dump.sql --tag mysql-jiradb-dc -- mysqldump --defaults-extra-file="$MYSQL_DEFAULTS_FILE" --single-transaction --quick --no-tablespaces "$MYSQL_DB"
