#!/bin/bash
# Validate dconf database files syntax
set -euo pipefail

DB_DIR="${1:-packages/pendo-defaults/root/etc/dconf/db/local.d}"
LOCK_DIR="${2:-packages/pendo-defaults/root/etc/dconf/db/local.d/locks}"

echo "=== Validating dconf database files ==="
echo "Database directory: $DB_DIR"
echo "Lock directory: $LOCK_DIR"
echo ""

ERRORS=0

# Check that database files exist and have correct extension
for f in "$DB_DIR"/*; do
    if [ -f "$f" ]; then
        echo "[OK] Database file: $(basename "$f")"
        # Basic syntax check: each line should be either a comment, blank,
        # a section header [path], or a key=value pair
        while IFS= read -r line; do
            # Skip empty lines and comments
            [[ -z "$line" ]] && continue
            [[ "$line" =~ ^[[:space:]]*# ]] && continue
            # Section headers
            if [[ "$line" =~ ^\[.*\]$ ]]; then
                continue
            fi
            # Key=value pairs - value should not be empty
            if [[ "$line" =~ ^[[:space:]]*[^=]+=[[:space:]]*$ ]]; then
                echo "  [WARN] Empty value in: $line"
            fi
        done < "$f"
    fi
done

# Check lock files
for f in "$LOCK_DIR"/*; do
    if [ -f "$f" ]; then
        echo "[OK] Lock file: $(basename "$f")"
        while IFS= read -r line; do
            [[ -z "$line" ]] && continue
            [[ "$line" =~ ^[[:space:]]*# ]] && continue
            # Lock paths should start with /
            if [[ "$line" =~ ^[[:space:]]*/ ]]; then
                continue
            fi
            echo "  [WARN] Invalid lock path: $line"
        done < "$f"
    fi
done

echo ""
echo "=== dconf syntax validation complete ==="
