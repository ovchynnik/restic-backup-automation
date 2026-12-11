# Restic Backup Automation

Резервні копії Jira-файлів та MySQL з Restic і systemd timers; порівняння snapshots та відновлення в окремий каталог.

## Вимоги

Linux, systemd, restic із підтримкою `--stdin-from-command`, MySQL client, jq. Окремий репозиторій Restic; доступ до S3 через роль або локальну конфігурацію. Перевірте відновлення до ввімкнення розкладу.

## Конфігурація

Перегляньте `atlassian-jira/jira.env.example` та `mysql.cnf.example`. Створіть `/etc/restic/jira.env`, `/etc/restic/mysql.cnf`, `/etc/restic/password` із правами 0600 (root). Пароль MySQL не передається аргументами процесу. Ініціалізуйте власний репозиторій `restic init` тільки після явного вибору його адреси. Встановіть `restic-jira.files`, `restic-excludes.txt` у `/etc/restic/` після рев'ю шляхів, скрипти в `/opt/restic-jira/`, unit-файли у `/etc/systemd/system/`. Перевірте абсолютні шляхи до бінарників. Після `systemctl daemon-reload` запустіть backup services вручну; увімкніть `restic-jira.timer` та `restic-mysql.timer` лише після успішного тесту. `restic-cleanup.timer` залишайте вимкненим до узгодження retention (30 днів, тільки два теги, окремий репозиторій).

Для ручного запуску задайте необхідні env-змінні в захищеній сесії:

```bash
bash atlassian-jira/restore-restic.sh --list --tag jira-dc-files
bash atlassian-jira/restore-restic.sh --mysql --destination ./restore-demo
bash atlassian-jira/restic-diff.sh jira-dc-files
```

Відновлення в новий каталог; SQL-імпорт окремо після перевірки. Backup MySQL і файлів не є атомарним спільним snapshot. Плануйте узгодженість застосунку окремо.

## Перевірки

Перед застосуванням перевіряйте конфігурацію у власному тестовому середовищі. Див. `SECURITY.md`. GitHub Actions ще не налаштовано.

## CI and license

GitHub Actions runs static checks and available local tests on push and pull requests. No live deployment or credentials are required. See `LICENSE` for license terms.
