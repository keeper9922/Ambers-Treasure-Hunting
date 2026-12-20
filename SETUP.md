# Первая настройка

1. Установить Unity **6000.3.18f1** через Unity Hub (строго эту версию).
2. Установить Git и Git LFS, затем один раз:
   ```powershell
   git lfs install
   ```
3. Настроить Smart Merge для сцен и префабов (поправить путь, если Unity стоит не там):
   ```powershell
   git config --global merge.unityyamlmerge.driver '"C:/Program Files/Unity/Hub/Editor/6000.3.18f1/Editor/Data/Tools/UnityYAMLMerge.exe" merge -p %O %B %A %A'
   ```
4. Клонировать репозиторий и открыть папку через Unity Hub.

## Правила работы
- Каждая задача — в своей ветке, в `main` через Pull Request.
- Одну сцену/префаб одновременно правит только один человек — договаривайтесь заранее.
- `.meta` всегда коммитится вместе с файлом.
- Перед открытием Unity — `git pull`.

## Claude Code
- `CLAUDE.md` — общие инструкции для Claude (коротко, по-английски — так экономнее по токенам).
- `.automated/` — всё наше для автоматизации: `hooks/log-history.ps1` пишет историю каждой сессии в `.automated/history/`. Эти файлы коммитятся вместе с работой, так что второй человек (и его Claude) видит, что делалось.
- Папка `.claude/` в git не хранится. Чтобы включить запись истории, один раз скопируйте `.automated/claude-settings.json` в `.claude/settings.json`.
- Ветки, созданные Claude, называются `automated/<название>`. В приложении Claude это задаётся настройкой префикса веток (Settings → Code → Branch prefix = `automated`).
- Не пишите в промптах пароли/токены — история уходит в GitHub.
- Личные настройки — в `.claude/settings.local.json` и `CLAUDE.local.md` (не коммитятся).
