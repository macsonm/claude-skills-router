#!/usr/bin/env bash
# 3.stage.sh — копирует выбранные скилы в output/Projects/<NN>.<Проект>/skills.
#
# База:      по умолчанию папка скрипта; переопределяется SKILLS_BASE=/путь
# Источник:  <BASE>/0.source/skills  (или SKILLS_SOURCE=/путь, или аргумент-директория)
# Правила:   <BASE>/script-rules/keep/*.txt  (проект = имя файла, @ИмяСписка = include)
# Результат: <BASE>/output/Projects/<NN>.<Проект>/skills/  + CHANGES.txt
#
# Использование:
#   bash 3.stage.sh                 — все проекты
#   bash 3.stage.sh Docker Cloud    — выбранные
#   bash 3.stage.sh /path/to/skills Docker   — внешний источник + проект

set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="${SKILLS_BASE:-$HERE}"

# --- порядок (= нумерация) папок проектов ---
ORDER="CyberSecurity Docker Kubernetes CI-CD Cloud Pentest WebAppSec SOC IR MalwareAnalysis ThreatIntel IAM NetworkSecurity Cryptography OT-ICS Mobile Phishing Ransomware VulnManagement Compliance"

# аргументы: директория -> источник, остальное -> имена проектов
SRC_ARG=""; PROJECTS=""
for a in "$@"; do
  if [ -d "$a" ]; then SRC_ARG="$a"; else PROJECTS="$PROJECTS $a"; fi
done

SOURCE="${SKILLS_SOURCE:-${SRC_ARG:-$BASE/0.source/skills}}"
KEEP="$BASE/script-rules/keep"
PROJECTS_DIR="$BASE/output/Projects"

[ -d "$SOURCE" ] || { echo "ОШИБКА: нет $SOURCE — сначала bash 1.discover.sh" >&2; exit 1; }
[ -d "$KEEP" ]   || { echo "ОШИБКА: нет правил $KEEP" >&2; exit 1; }
mkdir -p "$PROJECTS_DIR"

# если проекты не заданы — все из keep/
if [ -z "$PROJECTS" ]; then
  for f in "$KEEP"/*.txt; do PROJECTS="$PROJECTS $(basename "$f" .txt)"; done
fi

num_for() {
  target="$1"; i=0
  for p in $ORDER; do
    i=$(( i + 1 ))
    if [ "$p" = "$target" ]; then printf '%02d' "$i"; return 0; fi
  done
  printf '99'
}

resolve_list() {
  proj="$1"; seen="$2"
  f="$KEEP/$proj.txt"
  [ -f "$f" ] || { echo "ВНИМАНИЕ: нет script-rules/keep/$proj.txt" >&2; return 0; }
  case ",$seen," in *",$proj,"*) return 0 ;; esac
  seen="$seen,$proj"
  while IFS= read -r line; do
    line="${line%%#*}"
    line="$(printf '%s' "$line" | tr -d '[:blank:]')"
    [ -z "$line" ] && continue
    case "$line" in
      @*) resolve_list "${line#@}" "$seen" ;;
      *)  printf '%s\n' "$line" ;;
    esac
  done < "$f"
}

stage_one() {
  proj="$1"
  nn="$(num_for "$proj")"
  folder="$PROJECTS_DIR/$nn.$proj"
  dest="$folder/skills"
  changes="$folder/CHANGES.txt"
  echo "== $nn.$proj  ->  $dest"
  mkdir -p "$dest"
  : > "$changes"
  copied=0; new=0; upd=0; missing=0
  resolve_list "$proj" "" | sort -u > "/tmp/.kl_$$.txt"
  while IFS= read -r name; do
    [ -z "$name" ] && continue
    src="$SOURCE/$name"; dst="$dest/$name"
    if [ ! -d "$src" ]; then
      echo "   ! нет в source: $name"; missing=$(( missing + 1 )); continue
    fi
    if [ ! -d "$dst" ]; then status="NEW"; new=$(( new + 1 ))
    elif ! diff -rq "$src" "$dst" >/dev/null 2>&1; then status="UPDATED"; upd=$(( upd + 1 ))
    else status=""; fi
    if command -v rsync >/dev/null 2>&1; then rsync -a --delete "$src/" "$dst/"
    else rm -rf "$dst"; cp -R "$src" "$dst"; fi
    copied=$(( copied + 1 ))
    [ -n "$status" ] && printf '%s\t%s\n' "$status" "$name" >> "$changes"
  done < "/tmp/.kl_$$.txt"
  rm -f "/tmp/.kl_$$.txt"
  echo "   всего: $copied   новых: $new   обновлено: $upd   нет в source: $missing"
  if [ $(( new + upd )) -gt 0 ]; then echo "   что переносить — см. $changes"; else rm -f "$changes"; fi
}

for p in $PROJECTS; do stage_one "$p"; done

echo
echo "Готово. Проекты со скилами: $PROJECTS_DIR/<NN>.<Проект>/skills"
echo "CHANGES.txt показывает NEW/UPDATED — это переносите в свои реальные проекты."
