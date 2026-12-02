#!/usr/bin/env bash
set -euo pipefail

SOURCES_FILE="${1:-}"
# Patches for an extension live in <PATCHES_DIR>/<ExtensionName>/*.patch and are
# applied right after it is cloned. A patch that no longer applies fails the build.
PATCHES_DIR="${2:-$(dirname "$SOURCES_FILE")/patches}"
[ -d "$PATCHES_DIR" ] && PATCHES_DIR="$(cd "$PATCHES_DIR" && pwd)"

if [ -z "$SOURCES_FILE" ]; then
    echo "Usage: $0 <sources.txt>"
    exit 1
fi

echo "Reading extensions from $SOURCES_FILE..."

while IFS=$'\t ' read -r name url ref type; do
    # Strip DOS carriage returns
    name="${name//$'\r'/}"
    url="${url//$'\r'/}"
    ref="${ref//$'\r'/}"
    type="${type//$'\r'/}"

    # Skip comments and empty lines
    [[ -z "$name" || "$name" == \#* ]] && continue

    if [ "$type" == "skin" ]; then
        target_dir="/var/www/html/skins/$name"
    else
        target_dir="/var/www/html/extensions/$name"
    fi

    if [ -d "$target_dir" ]; then
        echo "Skipping $name ($type), already exists."
    else
        echo "Cloning $name ($type) [$ref]..."
        git clone --depth=1 --branch "$ref" "$url" "$target_dir"
        if [ -d "$PATCHES_DIR/$name" ]; then
            for patch in "$PATCHES_DIR/$name"/*.patch; do
                [ -e "$patch" ] || continue
                echo "Applying $(basename "$patch") to $name..."
                git -C "$target_dir" apply --verbose "$patch"
            done
        fi
    fi

done < "$SOURCES_FILE"
