#!/usr/bin/env bash
# 1.discover.sh — инвентаризация скилов и определение НОВЫХ (с прошлого baseline).
#
# База (рабочая папка) определяется автоматически:
#   - по умолчанию    : папка, где лежит этот скрипт
#   - можно задать явно: переменной окружения SKILLS_BASE=/путь
# Источник скилов:
#   - по умолчанию    : <BASE>/0.source/skills
#   - можно задать явно: SKILLS_SOURCE=/путь  ИЛИ  первым аргументом-директорией
#
# Использование:
#   bash 1.discover.sh                 — отчёт (baseline НЕ трогает)
#   bash 1.discover.sh --save          — то же + зафиксировать baseline
#   bash 1.discover.sh /path/to/skills — использовать внешнюю папку скилов
#   SKILLS_BASE=~/work bash 1.discover.sh
#
# Создаёт структуру папок при первом запуске и пишет отчёты в <BASE>/output/.

set -euo pipefail
REPO_URL="https://github.com/mukul975/Anthropic-Cybersecurity-Skills"

HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="${SKILLS_BASE:-$HERE}"

SAVE=0
SRC_ARG=""
for a in "$@"; do
  if [ "$a" = "--save" ]; then SAVE=1
  elif [ -d "$a" ]; then SRC_ARG="$a"
  fi
done

SOURCE="${SKILLS_SOURCE:-${SRC_ARG:-$BASE/0.source/skills}}"
KEEP="$BASE/script-rules/keep"
STATE="$BASE/output/state/known-skills.txt"
OUT="$BASE/output"

# --- авто-создание структуры ---
mkdir -p "$BASE/0.source/skills" "$OUT/state" "$KEEP"

# --- если скилов нет: подсказка по загрузке и выход ---
have_skills=0
for d in "$SOURCE"/*/; do [ -d "$d" ] && { have_skills=1; break; }; done
if [ "$have_skills" -eq 0 ]; then
  echo "В папке скилов пусто: $SOURCE"
  echo
  echo "Скачайте скилы из репозитория одним из способов и положите их так,"
  echo "чтобы получилось:  $BASE/0.source/skills/<имя-скила>/SKILL.md"
  echo
  echo "  Вариант A (git):"
  echo "    git clone $REPO_URL.git /tmp/acs"
  echo "    cp -R /tmp/acs/skills/* \"$BASE/0.source/skills/\""
  echo
  echo "  Вариант B (ZIP):"
  echo "    скачайте ZIP с $REPO_URL,"
  echo "    распакуйте и скопируйте содержимое папки skills/ в $BASE/0.source/skills/"
  echo
  echo "Затем снова: bash 1.discover.sh"
  exit 0
fi

if [ ! -d "$KEEP" ] || ! ls "$KEEP"/*.txt >/dev/null 2>&1; then
  echo "ВНИМАНИЕ: нет правил распределения в $KEEP"
  echo "Скопируйте папку script-rules/keep из репозитория со скриптами рядом с этим скриптом."
fi

# 1) все скилы сейчас
: > "$OUT/all-skills.txt"
for d in "$SOURCE"/*/; do
  [ -d "$d" ] || continue
  basename "$d"
done | sort -u > "$OUT/all-skills.txt"

# 2) baseline
[ -f "$STATE" ] || : > "$STATE"
sort -u "$STATE" > "$OUT/.known.tmp"

comm -23 "$OUT/all-skills.txt" "$OUT/.known.tmp" > "$OUT/new-skills.txt"
comm -13 "$OUT/all-skills.txt" "$OUT/.known.tmp" > "$OUT/removed-skills.txt"
rm -f "$OUT/.known.tmp"

# 3) нераспределённые
: > "$OUT/.assigned.tmp"
if ls "$KEEP"/*.txt >/dev/null 2>&1; then
  cat "$KEEP"/*.txt \
    | sed 's/#.*//' \
    | grep -v '^[[:space:]]*@' \
    | tr -d '[:blank:]' \
    | grep -v '^$' \
    | sort -u > "$OUT/.assigned.tmp"
fi
comm -23 "$OUT/all-skills.txt" "$OUT/.assigned.tmp" > "$OUT/unassigned.txt"
rm -f "$OUT/.assigned.tmp"

total=$(wc -l < "$OUT/all-skills.txt" | tr -d ' ')
newc=$(wc -l < "$OUT/new-skills.txt" | tr -d ' ')
remc=$(wc -l < "$OUT/removed-skills.txt" | tr -d ' ')
unc=$(wc -l < "$OUT/unassigned.txt" | tr -d ' ')

echo "База                : $BASE"
echo "Источник            : $SOURCE"
echo "Отчёты              : $OUT"
echo "Всего скилов        : $total"
echo "Новых (с baseline)  : $newc    -> output/new-skills.txt"
echo "Исчезло (с baseline): $remc    -> output/removed-skills.txt"
echo "Не распределено      : $unc    -> output/unassigned.txt"
echo

if [ "$newc" -gt 0 ]; then
  echo "НОВЫЕ скилы:"; sed 's/^/  + /' "$OUT/new-skills.txt"; echo
fi
if [ "$unc" -gt 0 ]; then
  echo "НЕ распределены ни в один проект (добавьте в нужный script-rules/keep/*.txt):"
  sed 's/^/  ? /' "$OUT/unassigned.txt"; echo
  echo "Подсказка по распределению: bash 2.classify.sh"
  echo
fi

if [ "$SAVE" -eq 1 ]; then
  cp "$OUT/all-skills.txt" "$STATE"
  echo "baseline зафиксирован: $STATE"
else
  echo "baseline НЕ изменён. Чтобы зафиксировать текущий список: bash 1.discover.sh --save"
fi
