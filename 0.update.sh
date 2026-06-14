#!/usr/bin/env bash
# 0.update.sh — СКАЧИВАЕТ свежие скилы из GitHub в 0.source/skills (обновление).
#
# ВНИМАНИЕ: это ЕДИНСТВЕННЫЙ скрипт, который обращается в интернет (к github.com).
# Остальные (1/2/3) работают только локально.
#
# Способ загрузки: git (если установлен) либо curl+tar как запасной вариант.
#
# База:    по умолчанию папка скрипта; переопределяется SKILLS_BASE=/путь
# Источник назначения: <BASE>/0.source/skills
#
# Использование:
#   bash 0.update.sh           — добавить/обновить скилы (НЕ удаляет локальные)
#   bash 0.update.sh --mirror  — точное зеркало репо (удаляет скилы, исчезнувшие upstream)
#   REPO_BRANCH=main bash 0.update.sh

set -euo pipefail
REPO_OWNER="mukul975"
REPO_NAME="Anthropic-Cybersecurity-Skills"
REPO_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}"
BRANCH="${REPO_BRANCH:-main}"

HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="${SKILLS_BASE:-$HERE}"
DEST="$BASE/0.source/skills"
CACHE="$BASE/.cache/repo"

MIRROR=0
[ "${1:-}" = "--mirror" ] && MIRROR=1

mkdir -p "$DEST" "$BASE/.cache"

echo "Обновление скилов из $REPO_URL (ветка $BRANCH)"
echo "Назначение: $DEST"
echo

# --- 1. получаем репозиторий ---
SRC_SKILLS=""
if command -v git >/dev/null 2>&1; then
  if [ -d "$CACHE/.git" ]; then
    echo "[git] обновляю локальную копию..."
    git -C "$CACHE" fetch --depth 1 origin "$BRANCH"
    git -C "$CACHE" reset --hard "origin/$BRANCH"
  else
    echo "[git] клонирую (depth 1)..."
    rm -rf "$CACHE"
    git clone --depth 1 -b "$BRANCH" "${REPO_URL}.git" "$CACHE"
  fi
  SRC_SKILLS="$CACHE/skills"
else
  echo "[curl] git не найден, скачиваю tarball..."
  TARBALL="$BASE/.cache/repo.tar.gz"
  curl -fL "https://codeload.github.com/${REPO_OWNER}/${REPO_NAME}/tar.gz/refs/heads/${BRANCH}" -o "$TARBALL"
  rm -rf "$BASE/.cache/extract"; mkdir -p "$BASE/.cache/extract"
  tar -xzf "$TARBALL" -C "$BASE/.cache/extract"
  SRC_SKILLS="$(find "$BASE/.cache/extract" -maxdepth 2 -type d -name skills | head -1)"
fi

if [ -z "$SRC_SKILLS" ] || [ ! -d "$SRC_SKILLS" ]; then
  echo "ОШИБКА: не нашёл папку skills/ в репозитории." >&2
  exit 1
fi

# --- 2. считаем до ---
before=$(find "$DEST" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ')

# --- 3. синхронизируем skills/ -> 0.source/skills ---
if command -v rsync >/dev/null 2>&1; then
  if [ "$MIRROR" -eq 1 ]; then
    rsync -a --delete --exclude 'README.txt' --exclude '.gitkeep' "$SRC_SKILLS/" "$DEST/"
  else
    rsync -a --exclude 'README.txt' --exclude '.gitkeep' "$SRC_SKILLS/" "$DEST/"
  fi
else
  # без rsync: cp -R каждой папки-скила
  for d in "$SRC_SKILLS"/*/; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    rm -rf "$DEST/$name"; cp -R "$d" "$DEST/$name"
  done
fi

# --- 4. считаем после ---
after=$(find "$DEST" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ')

echo
echo "Готово. Скилов в 0.source/skills: было $before -> стало $after"
[ "$MIRROR" -eq 1 ] && echo "(режим --mirror: удалены скилы, исчезнувшие в upstream)"
echo
echo "Дальше:"
echo "  bash 1.discover.sh        # покажет, что нового / не распределено"
echo "  bash 2.classify.sh        # (опц.) куда отнести новые скилы"
echo "  bash 3.stage.sh           # разложить по проектам"
