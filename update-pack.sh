#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/packwiz-updater.conf"
BOOTSTRAP_JAR="packwiz-installer-bootstrap.jar"

GH_HOST="https://github.com"
BOOTSTRAP_PATH="/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar"
BOOTSTRAP_URL="${GH_HOST}${BOOTSTRAP_PATH}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}=== Packwiz Auto-Updater ===${NC}"

if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
else
    echo -e "${YELLOW}Первый запуск! Настроим параметры (сохранятся в packwiz-updater.conf).${NC}"
    read -rp "1. Вставь прямую (Raw) ссылку на pack.toml: " PACK_URL
    read -rp "2. Укажи путь к папке сборки (Enter = папка со скриптом): " GAME_DIR
    GAME_DIR="${GAME_DIR:-$SCRIPT_DIR}"

    cat <<EOF > "$CONFIG_FILE"
PACK_URL="$PACK_URL"
GAME_DIR="$GAME_DIR"
EOF
    echo -e "${GREEN}Настройки сохранены!${NC}\n"
fi

mkdir -p "$GAME_DIR"
cd "$GAME_DIR"

TMP_TOML=$(mktemp)
trap 'rm -f "$TMP_TOML"' EXIT

echo "Проверяем метаданные сборки..."
if ! curl -fsSL "$PACK_URL" -o "$TMP_TOML"; then
    echo -e "${RED}Ошибка: не удалось скачать pack.toml. Проверь ссылку или интернет.${NC}"
    exit 1
fi

PACK_NAME=$(grep -E '^name\s*=' "$TMP_TOML" | head -n1 | cut -d'"' -f2)
MC_VERSION=$(grep -E '^minecraft\s*=' "$TMP_TOML" | head -n1 | cut -d'"' -f2)

echo -e "Сборка: ${GREEN}${PACK_NAME:-Unknown}${NC} | Minecraft: ${GREEN}${MC_VERSION:-Unknown}${NC}"

REQUIRED_JAVA=17
if [[ "$MC_VERSION" == 1.20.5* || "$MC_VERSION" == 1.21* ]]; then
    REQUIRED_JAVA=21
elif [[ "$MC_VERSION" == 1.16* || "$MC_VERSION" == 1.12* ]]; then
    REQUIRED_JAVA=8
fi

JAVA_BIN=""
SEARCH_PATHS=(
    "$HOME/.tlauncher/jvms"
    "$HOME/.minecraft/runtime"
    "$HOME/Library/Application Support/minecraft/runtime"
    "${APPDATA:-}/.tlauncher/jvms"
    "${APPDATA:-}/.minecraft/runtime"
)

for base in "${SEARCH_PATHS[@]}"; do
    if [[ -d "$base" ]]; then
        FOUND=$(find "$base" -type f \( -name "java" -o -name "java.exe" \) 2>/dev/null | grep -E "($REQUIRED_JAVA|jre-gamma|jre-delta)" | head -n1 || true)
        if [[ -n "$FOUND" ]]; then
            JAVA_BIN="$FOUND"
            break
        fi
    fi
done

if [[ -z "$JAVA_BIN" ]] && command -v java >/dev/null 2>&1; then
    JAVA_BIN="java"
fi

if [[ -z "$JAVA_BIN" ]]; then
    echo -e "${RED}Ошибка: Java $REQUIRED_JAVA не найдена! Запусти чистый Minecraft $MC_VERSION в лаунчере один раз.${NC}"
    exit 1
fi

if [[ ! -f "$BOOTSTRAP_JAR" ]]; then
    echo "Скачиваем $BOOTSTRAP_JAR..."
    curl -fsSL "$BOOTSTRAP_URL" -o "$BOOTSTRAP_JAR"
fi

echo -e "${YELLOW}Синхронизация модов...${NC}"
"$JAVA_BIN" -jar "$BOOTSTRAP_JAR" -g -s client "$PACK_URL"

echo -e "${GREEN}Готово! Сборка актуальна, можно запускать игру.${NC}"
