#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
base=$PWD/atlassian-jira
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/bin"
export MOCK_LOG="$tmp/args" RESTIC_REPOSITORY="$tmp/mock-repo" PATH="$tmp/bin:$PATH"
cat > "$tmp/bin/restic" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$MOCK_LOG"
if [[ $1 == snapshots && ${*: -1} == --json ]]; then
  echo '[{"id":"new-id","time":"2026-01-02"},{"id":"old-id","time":"2026-01-01"}]'
fi
EOF
chmod +x "$tmp/bin/restic"
check() { printf 'PASS: %s\n' "$1"; }
bash "$base/restore-restic.sh" --help >/dev/null; check help
if bash "$base/restore-restic.sh" --destination "$tmp" 2>/dev/null; then exit 1; fi; check refuses-existing-directory
if bash "$base/restore-restic.sh" --snapshot 2>/dev/null; then exit 1; fi; check missing-argument
bash "$base/restore-restic.sh" --list --tag jira-dc-files; grep -Fxq snapshots "$MOCK_LOG"; check list
bash "$base/restore-restic.sh" --destination "$tmp/new folder" --include '$(touch SHOULD_NOT_EXIST)' >/dev/null
[[ -d "$tmp/new folder" && ! -e SHOULD_NOT_EXIST ]]; grep -Fxq '$(touch SHOULD_NOT_EXIST)' "$MOCK_LOG"; check safe-argument-passing
bash "$base/restore-restic.sh" --mysql --destination "$tmp/sql" >/dev/null; grep -Fxq mysql-jiradb-dc "$MOCK_LOG"; check mysql-restore-filter
bash "$base/restic-diff.sh" jira-dc-files; [[ $(sed -n '2p' "$MOCK_LOG") == old-id && $(sed -n '3p' "$MOCK_LOG") == new-id ]]; check snapshot-order
export MYSQL_DB=demo MYSQL_DEFAULTS_FILE="$tmp/mysql.cnf"
touch "$MYSQL_DEFAULTS_FILE"; chmod 644 "$MYSQL_DEFAULTS_FILE"
if bash "$base/backup-mysql.sh" 2>/dev/null; then exit 1; fi; check insecure-config-rejected
chmod 600 "$MYSQL_DEFAULTS_FILE"; bash "$base/backup-mysql.sh"; grep -Fxq -- --stdin-from-command "$MOCK_LOG"; check mysql-backup-command
