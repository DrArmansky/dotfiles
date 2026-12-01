# dotfiles

## Claude Code status line

Показывает: папку, модель, % контекста, git-ветку, остаток лимитов (5h и week).

Зависимости: `jq`, `git` (macOS: `brew install jq`).

1. Скопировать скрипт (из корня репозитория):

   ```bash
   mkdir -p ~/.claude
   cp -i claude/statusline-command.sh ~/.claude/
   ```

2. Добавить в `~/.claude/settings.json`, сохранив остальные настройки:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/.claude/statusline-command.sh"
     }
   }
   ```

3. Перезапустить Claude Code.
