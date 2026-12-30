#!/bin/bash
# Boot smoke test for a Pendo live ISO in QEMU. Checks that the kernel and
# initramfs start the live system and reach a login prompt on the serial
# console. Needs qemu-system-x86_64 and xorriso.
#   ./build/test-iso-vm.sh <iso> [timeout-seconds]
set -euo pipefail
ISO="${1:?usage: $0 <iso> [timeout-seconds]}"
LIMIT="${2:-1500}"
VOLID="${PENDO_ISO_VOLID:-Fedora-CSMC-Live-45}"
LOG="${PENDO_VM_LOG:-$PWD/vm-boot.log}"
[ -f "$ISO" ] || { echo "No ISO: $ISO" >&2; exit 1; }
for c in qemu-system-x86_64 xorriso; do
  command -v "$c" >/dev/null || { echo "Missing: $c" >&2; exit 1; }
done

T="$(mktemp -d)"; trap 'rm -rf "$T"; [ -n "${QPID:-}" ] && kill "$QPID" 2>/dev/null || true' EXIT
xorriso -osirrox on -indev "$ISO" -extract /images/pxeboot/vmlinuz "$T/vmlinuz" \
  -extract /images/pxeboot/initrd.img "$T/initrd.img" >/dev/null 2>&1
[ -s "$T/vmlinuz" ] && [ -s "$T/initrd.img" ] || { echo "ISO has no /images/pxeboot kernel or initrd" >&2; exit 1; }

ACCEL="tcg"
[ -r /dev/kvm ] && { ACCEL="kvm"; }
qemu-system-x86_64 \
  -machine q35 -m 3072 -smp 2 -accel "$ACCEL" \
  -kernel "$T/vmlinuz" -initrd "$T/initrd.img" \
  -append "root=live:CDLABEL=$VOLID rd.live.image console=ttyS0 systemd.show_status=1 quiet" \
  -drive file="$ISO",media=cdrom,readonly=on -boot d \
  -display none -serial file:"$LOG" -no-reboot -monitor none &
QPID=$!

for _ in $(seq 1 "$LIMIT"); do
  sleep 1
  if grep -qE 'login:|Started livesys|Reached target Graphical Interface' "$LOG" 2>/dev/null; then
    echo "VM BOOT OK ($ACCEL): boot marker found after ${_}s"
    tail -n 5 "$LOG"
    exit 0
  fi
  kill -0 "$QPID" 2>/dev/null || { echo "QEMU exited before boot marker" >&2; tail -n 40 "$LOG" >&2; exit 1; }
done
echo "VM boot timed out after ${LIMIT}s" >&2
tail -n 60 "$LOG" >&2
exit 1
