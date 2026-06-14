# claude-skills-router

Раскладывает скилы из репозитория
[Anthropic-Cybersecurity-Skills](https://github.com/mukul975/Anthropic-Cybersecurity-Skills)
по тематическим проектам для Claude Code.

Скрипты самодостаточны: сами создают структуру папок, скачивают скилы с GitHub,
определяют новые/обновлённые и раскладывают их по проектам с нумерацией.

## Установка

```bash
git clone https://github.com/<your-account>/claude-skills-router.git
cd claude-skills-router
chmod +x *.sh
```

Все команды ниже запускаются из корня склонированного репозитория.

## Быстрый старт

```bash
bash 0.update.sh          # скачать/обновить скилы с GitHub  (ходит в сеть)
bash 1.discover.sh        # инвентаризация: новые / нераспределённые
bash 2.classify.sh        # (опц.) подсказать проект для нераспределённых
bash 3.stage.sh           # разложить по output/Projects/<NN>.<Проект>/skills
bash 1.discover.sh --save # зафиксировать baseline (для отслеживания новых)
```

Результат — в `output/Projects/<NN>.<Проект>/skills/`. Оттуда копируете нужные
скилы в `.claude/skills/` своих реальных проектов Claude Code.

## Скрипты (порядок использования)

0. **0.update.sh** — скачивает/обновляет скилы из GitHub в `0.source/skills`.
   ЕДИНСТВЕННЫЙ скрипт, который ходит в сеть. Использует `git` (либо `curl`+`tar`
   как запасной вариант).
   - `bash 0.update.sh` — добавить/обновить (локальные скилы не удаляет)
   - `bash 0.update.sh --mirror` — точное зеркало репо (удаляет исчезнувшие upstream)
1. **1.discover.sh** — инвентаризация: все скилы, новые (с baseline), нераспределённые.
   - `bash 1.discover.sh` — отчёт
   - `bash 1.discover.sh --save` — зафиксировать baseline
2. **2.classify.sh** — *(опц.)* подсказывает проект для нераспределённых скилов
   по ключевым словам.
3. **3.stage.sh** — раскладывает скилы в `output/Projects/<NN>.<Проект>/skills`.
   - `bash 3.stage.sh` — все проекты
   - `bash 3.stage.sh Docker Cloud` — выбранные

## Настройка путей (необязательно)

По умолчанию рабочая папка = корень репозитория, источник = `./0.source/skills`.
Переопределяется переменными окружения:

```bash
SKILLS_BASE=/path/to/workdir bash 1.discover.sh     # другая рабочая папка
SKILLS_SOURCE=/path/to/skills bash 3.stage.sh        # внешняя папка со скилами
bash 3.stage.sh /path/to/skills Docker               # источник аргументом
```

## Структура

```
claude-skills-router/
├── 0.update.sh           ← обновление скилов с GitHub (сеть)
├── 1.discover.sh
├── 2.classify.sh
├── 3.stage.sh
├── script-rules/
│   └── keep/             ← ЛОГИКА: какой скил в какой проект (20 файлов)
├── 0.source/skills/      ← скачанные скилы (создаётся, в .gitignore)
├── .cache/               ← локальная копия репо для git pull (создаётся, в .gitignore)
└── output/               ← всё генерируемое (в .gitignore):
    ├── Projects/
    │   ├── 01.CyberSecurity/skills/   (+ CHANGES.txt)
    │   ├── 02.Docker/skills/
    │   └── ...                        (нумерация из ORDER в 3.stage.sh)
    ├── state/            baseline (для детекта новых)
    └── *.txt             отчёты discover (all/new/removed/unassigned)
```

## Проекты и правила (keep-списки)

Распределение задаётся файлами `script-rules/keep/<Проект>.txt`. По умолчанию
есть 20 проектов (Docker, Kubernetes, Cloud, CI-CD, Pentest, SOC, IR,
MalwareAnalysis, ThreatIntel, IAM, NetworkSecurity, Cryptography, OT-ICS, Mobile,
Phishing, Ransomware, WebAppSec, VulnManagement, Compliance) и хаб CyberSecurity.

Правила keep-списков:
- Одно имя директории-скила на строку. `#` — комментарий.
- `@ИмяСписка` включает другой список целиком (хаб CyberSecurity = все домены).

Добавить свой проект:
1. создайте `script-rules/keep/<Имя>.txt` со списком скилов;
2. добавьте `<Имя>` в строку `ORDER` в начале `3.stage.sh` (для нумерации папки);
3. при желании добавьте `@<Имя>` в `script-rules/keep/CyberSecurity.txt`.

## CHANGES.txt

После `3.stage.sh` в каждой папке `output/Projects/<NN>.<Проект>/`:
`NEW` — новый скил, `UPDATED` — содержимое изменилось. Это и переносите в проекты.

## Заметки

- В сеть ходит ТОЛЬКО `0.update.sh`. Скрипты 1/2/3 — полностью офлайн.
- Скрипты совместимы с bash на macOS/Linux. Запуск: `bash N.script.sh`
  или `chmod +x *.sh` и `./N.script.sh`.
- Скилы и сгенерированный вывод не коммитятся (см. `.gitignore`) — в репозитории
  хранятся только скрипты и правила распределения.

## Лицензия

Скрипты — на ваше усмотрение. Сами скилы принадлежат их репозиторию-источнику
([Anthropic-Cybersecurity-Skills](https://github.com/mukul975/Anthropic-Cybersecurity-Skills)),
соблюдайте его лицензию.
