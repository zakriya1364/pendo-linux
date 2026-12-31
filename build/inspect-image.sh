#!/bin/bash
# Pendo Linux 2.1 — Image Inspection Script
# Runs inside the KIWI build container after ISO creation
# Generates pendo-image-inspection.txt diagnostic artifact
set -euo pipefail

IMAGE_ROOT="${1:-/__w/pendo-linux/pendo-linux/build/work/kiwi-target-*/build/image-root}"
OUTPUT="${2:-/__w/pendo-linux/pendo-linux/build/logs/pendo-image-inspection.txt}"

# Find the actual image root
if [ -z "$IMAGE_ROOT" ] || [ "$IMAGE_ROOT" = "/__w/pendo-linux/pendo-linux/build/work/kiwi-target-*/build/image-root" ]; then
    IMAGE_ROOT=$(find /__w/pendo-linux/pendo-linux/build/work -name "image-root" -type d 2>/dev/null | head -n1)
fi

if [ -z "$IMAGE_ROOT" ] || [ ! -d "$IMAGE_ROOT" ]; then
    echo "ERROR: Could not find image root" >&2
    exit 1
fi

echo "=== Pendo Linux 2.1 Image Inspection Report ===" > "$OUTPUT"
echo "Date: $(date -Iseconds)" >> "$OUTPUT"
echo "Image root: $IMAGE_ROOT" >> "$OUTPUT"
echo "" >> "$OUTPUT"

echo "=== 1. Installed RPM Inventory ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
chroot "$IMAGE_ROOT" rpm -qa --qf "%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n" 2>/dev/null | sort >> "$OUTPUT" 2>&1 || echo "RPM query failed" >> "$OUTPUT"
echo "" >> "$OUTPUT"

echo "=== 2. Pendo Package Versions ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
chroot "$IMAGE_ROOT" rpm -q pendo-defaults pendo-release 2>/dev/null >> "$OUTPUT" || echo "Pendo packages not found via rpm -q" >> "$OUTPUT"
echo "" >> "$OUTPUT"

echo "=== 3. Important Pendo File Existence Checks ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
check_file() {
    local path="$1"
    if [ -e "$IMAGE_ROOT$path" ]; then
        echo "[PRESENT] $path" >> "$OUTPUT"
        ls -la "$IMAGE_ROOT$path" >> "$OUTPUT" 2>&1
    else
        echo "[MISSING] $path" >> "$OUTPUT"
    fi
}

check_file "/etc/os-release"
check_file "/usr/share/backgrounds/pendo/pendo-default.webp"
check_file "/usr/share/icons/hicolor/scalable/apps/pendo-logo.svg"
check_file "/usr/share/plymouth/themes/pendo/logo.png"
check_file "/usr/share/plymouth/themes/pendo/pendo.plymouth"
check_file "/usr/share/plymouth/themes/pendo/pendo.script"
check_file "/etc/xdg/fastfetch/config.jsonc"
check_file "/etc/dconf/db/local.d/01-pendo-desktop"
check_file "/etc/dconf/db/local.d/locks/01-pendo-locks"
check_file "/usr/bin/pendo-lab-reset"
check_file "/usr/libexec/pendo/home-backup"
check_file "/usr/libexec/pendo/flatpak-apps"
check_file "/usr/share/pendo/logo/pendo-ansi.txt"
check_file "/usr/share/pendo/gnome-initial-setup-vendor.conf"
check_file "/etc/pendo"
check_file "/etc/skel/Portfolio/Code"
check_file "/etc/skel/Portfolio/Media"
check_file "/etc/skel/Portfolio/Documents"
check_file "/etc/ssh/sshd_config.d/10-pendo.conf"
check_file "/etc/gitconfig"
check_file "/etc/profile.d/pendo-dev.sh"
echo "" >> "$OUTPUT"

echo "=== 4. /etc/os-release Contents ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
if [ -f "$IMAGE_ROOT/etc/os-release" ]; then
    cat "$IMAGE_ROOT/etc/os-release" >> "$OUTPUT"
else
    echo "/etc/os-release not found" >> "$OUTPUT"
fi
echo "" >> "$OUTPUT"

echo "=== 5. Plymouth Selected Theme Evidence ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
if [ -f "$IMAGE_ROOT/etc/plymouth/plymouthd.conf" ]; then
    echo "plymouthd.conf contents:" >> "$OUTPUT"
    cat "$IMAGE_ROOT/etc/plymouth/plymouthd.conf" >> "$OUTPUT"
else
    echo "/etc/plymouth/plymouthd.conf not found (owned by plymouth package)" >> "$OUTPUT"
fi
if [ -d "$IMAGE_ROOT/usr/share/plymouth/themes/pendo" ]; then
    echo "Pendo Plymouth theme directory exists" >> "$OUTPUT"
    ls -la "$IMAGE_ROOT/usr/share/plymouth/themes/pendo/" >> "$OUTPUT"
else
    echo "Pendo Plymouth theme directory NOT found" >> "$OUTPUT"
fi
echo "" >> "$OUTPUT"

echo "=== 6. Initramfs Plymouth Asset Evidence ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
if [ -f "$IMAGE_ROOT/Fedora.x86_64-45.initrd" ] || [ -f "$IMAGE_ROOT/initramfs-*.img" ]; then
    INITRD=$(find "$IMAGE_ROOT" -name "Fedora.x86_64-45.initrd" -o -name "initramfs-*.img" 2>/dev/null | head -n1)
    echo "Initramfs found: $INITRD" >> "$OUTPUT"
    if command -v lsinitrd >/dev/null 2>&1; then
        echo "Initramfs contents (plymouth-related):" >> "$OUTPUT"
        lsinitrd "$INITRD" 2>/dev/null | grep -i plymouth >> "$OUTPUT" || echo "No plymouth files found in initramfs" >> "$OUTPUT"
    elif command -v lsinitramfs >/dev/null 2>&1; then
        echo "Initramfs contents (plymouth-related):" >> "$OUTPUT"
        lsinitramfs "$INITRD" 2>/dev/null | grep -i plymouth >> "$OUTPUT" || echo "No plymouth files found in initramfs" >> "$OUTPUT"
    else
        echo "No initramfs inspection tool available (lsinitrd/lsinitramfs)" >> "$OUTPUT"
    fi
else
    echo "No initramfs file found in image root" >> "$OUTPUT"
fi
echo "" >> "$OUTPUT"

echo "=== 7. COSMIC Configuration Validation ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
COSMIC_SYSTEM_DIR="/usr/share/cosmic"
if [ -d "$IMAGE_ROOT$COSMIC_SYSTEM_DIR" ]; then
    echo "System-wide COSMIC config directory exists: $COSMIC_SYSTEM_DIR" >> "$OUTPUT"
    find "$IMAGE_ROOT$COSMIC_SYSTEM_DIR" -type f -name "*.ron" >> "$OUTPUT" 2>&1 || echo "No RON files found" >> "$OUTPUT"
else
    echo "System-wide COSMIC config directory NOT found: $COSMIC_SYSTEM_DIR" >> "$OUTPUT"
    echo "This is expected if cosmic-config-fedora is not installed" >> "$OUTPUT"
fi
if [ -d "$IMAGE_ROOT/home/.config/cosmic" ] || [ -d "$IMAGE_ROOT/root/.config/cosmic" ]; then
    echo "User COSMIC config directory exists" >> "$OUTPUT"
    find "$IMAGE_ROOT" -path "*/.config/cosmic/*" -type f -name "*.ron" >> "$OUTPUT" 2>&1 || echo "No user RON files found" >> "$OUTPUT"
else
    echo "No user COSMIC config directory found (expected for fresh image)" >> "$OUTPUT"
fi
echo "" >> "$OUTPUT"

echo "=== 8. Package Group Availability ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
chroot "$IMAGE_ROOT" dnf5 list available pendo-base pendo-desktop pendo-education pendo-admin pendo-optional 2>/dev/null >> "$OUTPUT" || echo "Package groups not available via dnf5 (expected — pendo-package-groups.xml not installed as comps)" >> "$OUTPUT"
echo "" >> "$OUTPUT"

echo "=== 9. Failed or Inconclusive Checks ===" >> "$OUTPUT"
echo "---" >> "$OUTPUT"
# Re-check critical files and report failures
FAILURES=0
for f in "/etc/os-release" "/usr/share/backgrounds/pendo/pendo-default.webp" "/usr/share/plymouth/themes/pendo/logo.png" "/usr/share/plymouth/themes/pendo/pendo.script" "/etc/xdg/fastfetch/config.jsonc"; do
    if [ ! -e "$IMAGE_ROOT$f" ]; then
        echo "FAILURE: $f not found in image" >> "$OUTPUT"
        FAILURES=$((FAILURES + 1))
    fi
done
if [ $FAILURES -eq 0 ]; then
    echo "No failures detected" >> "$OUTPUT"
else
    echo "Total failures: $FAILURES" >> "$OUTPUT"
fi
echo "" >> "$OUTPUT"

echo "=== End of Report ===" >> "$OUTPUT"
echo "Report generated at: $OUTPUT"
cat "$OUTPUT"
