#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://www.unicode.org/Public/16.0.0/ucd"
FILES=(UnicodeData.txt SpecialCasing.txt)
MAX_RETRIES=3
RETRY_DELAY=2

for file in "${FILES[@]}"; do
    url="${BASE_URL}/${file}"
    echo "Downloading $file ..."

    success=false
    for ((i=1; i<=MAX_RETRIES; i++)); do
        if curl -fsSL -o "$file" "$url"; then
            if [[ -s "$file" ]]; then
                echo "✅ Download successful: $file"
                success=true
                break
            else
                echo "⚠️  Downloaded file is empty (attempt $i/$MAX_RETRIES)"
                rm -f "$file"
            fi
        else
            echo "❌ Failed to download (attempt $i/$MAX_RETRIES)"
            rm -f "$file"
        fi

        if (( i < MAX_RETRIES )); then
            echo "⏳ Retrying in ${RETRY_DELAY}s..."
            sleep "$RETRY_DELAY"
        fi
    done

    if [[ "$success" == false ]]; then
        echo "❌ Giving up after $MAX_RETRIES attempts: $file"
    fi
done
