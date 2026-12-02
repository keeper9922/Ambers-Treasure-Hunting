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
- `.claude/settings.json` + `.claude/hooks/log-history.ps1` — хуки, которые пишут историю каждой сессии в `.claude/history/`. Эти файлы коммитятся вместе с работой, так что второй человек (и его Claude) видит, что делалось.
- Не пишите в промптах пароли/токены — история уходит в GitHub.
- Личные настройки — в `.claude/settings.local.json` и `CLAUDE.local.md` (не коммитятся).
