#!/bin/bash
# Builds the Pendo Linux live ISO from Fedora's KIWI descriptions for Fedora 45
# COSMIC, pinned to a fixed commit.
# Run as root inside a disposable Fedora 45 container/VM with kiwi installed:
#   dnf install kiwi kiwi-systemdeps distribution-gpg-keys
#   PENDO_CONFIRM=yes ./build/build-iso-kiwi.sh
set -euo pipefail
. "$(dirname "$0")/common.sh"

# Pinned Fedora image description. forge.fedoraproject.org is the source of
# truth; pagure.io is retired and its f45-less copy is stale.
KIWI_REPO="${PENDO_KIWI_REPO:-https://forge.fedoraproject.org/releng/kiwi-descriptions.git}"
KIWI_BRANCH="${PENDO_KIWI_BRANCH:-f45}"
KIWI_COMMIT="${PENDO_KIWI_COMMIT:-daf359394913068f4fc18a8b7aafc404caeb8257}"
KIWI_FILE="Fedora.kiwi"
KIWI_PROFILE="COSMIC-Live"
ISO_NAME="pendo-linux-2.1-x86_64.iso"
ISO_VOLID="Fedora-CSMC-Live-45"

[ "$(id -u)" -eq 0 ] || { echo "Run as root in the Fedora 45 build container: sudo $0"; exit 1; }
for c in git kiwi-ng python3; do
  command -v "$c" >/dev/null || { echo "Missing: $c (dnf install kiwi kiwi-systemdeps distribution-gpg-keys)"; exit 1; }
done
[ "${PENDO_CONFIRM:-}" = yes ] || { echo "Re-run with PENDO_CONFIRM=yes inside the build container."; exit 1; }

SRC="$WORK/kiwi-descriptions"
rm -rf "$SRC"
git clone --branch "$KIWI_BRANCH" "$KIWI_REPO" "$SRC" 2>&1
ACTUAL="$(git -C "$SRC" rev-parse HEAD)"
[ "$ACTUAL" = "$KIWI_COMMIT" ] || { echo "ERROR: $KIWI_BRANCH HEAD is $ACTUAL, expected pinned $KIWI_COMMIT. Refusing to build." >&2; exit 1; }
echo "Using kiwi-descriptions $KIWI_BRANCH at pinned commit $ACTUAL"

# Build the local Pendo RPM repository so pendo-release is available.
if [ ! -s "$ROOT/build/repo/pendo-release-"*.rpm 2>/dev/null ] || [ ! -s "$ROOT/build/repo/pendo-defaults-"*.rpm 2>/dev/null ]; then
  "$ROOT/build/build-rpm.sh"
fi
[ -s "$ROOT/build/repo/pendo-release-"*.rpm ] || { echo "ERROR: pendo-release RPM missing from $ROOT/build/repo" >&2; exit 1; }
[ -s "$ROOT/build/repo/pendo-defaults-"*.rpm ] || { echo "ERROR: pendo-defaults RPM missing from $ROOT/build/repo" >&2; exit 1; }

# Integrate pendo-release into the COSMIC image description.
# Replace Fedora's cosmic release package and expose the local repo to KIWI.
PENDO_REPO="$(cd "$ROOT/build/repo" && pwd)"
python3 - "$SRC" "$PENDO_REPO" <<'PY'
import pathlib, sys
src = pathlib.Path(sys.argv[1])
repo = pathlib.Path(sys.argv[2])
cosmic = src / "teams" / "cosmic.xml"
text = cosmic.read_text()
text = text.replace("fedora-release-cosmic", "pendo-release")
# Install pendo-defaults alongside the release package in the COSMIC image.
if 'pendo-defaults' not in text:
    text = text.replace(
        '<package name="pendo-release"/>',
        '<package name="pendo-release"/>\n\t\t<package name="pendo-defaults"/>',
    )
cosmic.write_text(text)

kiwi = src / "Fedora.kiwi"
text = kiwi.read_text()
block = (
    '\t<repository type="rpm-dir" alias="pendo">\n'
    f'\t\t<source path="file://{repo}"/>\n'
    '\t</repository>\n'
)
if 'alias="pendo"' not in text:
    text = text.replace("</image>", block + "</image>", 1)
kiwi.write_text(text)
print("Integrated pendo-release, pendo-defaults and local pendo repo into KIWI description")
PY

# Upstream kiwi-build wrapper passes --color-output, which the packaged
# kiwi-ng in Fedora 45 rejects. Call kiwi-ng directly with the same ISO label
# arguments the wrapper would generate.
ISO_ARGS="$(cd "$SRC" && python3 scripts/fedora-live-iso-label-generator "$KIWI_FILE" "$KIWI_PROFILE" --output-kiwi-args)"
# shellcheck disable=SC2086
STAMP="$(date +%Y%m%d-%H%M%S)"
OUTDIR="$ROOT/build/out/$STAMP"
TARGET="$WORK/kiwi-target-$STAMP"
mkdir -p "$ROOT/build/out" "$ROOT/build/logs" "$TARGET"
LOG="$ROOT/build/logs/kiwi-$STAMP.log"
( cd "$SRC" && kiwi-ng --type=iso --profile="$KIWI_PROFILE" --kiwi-file="$KIWI_FILE" \
    --debug system build --description "$SRC" --target-dir "$TARGET" $ISO_ARGS ) 2>&1 | tee "$LOG"
[ "${PIPESTATUS[0]}" -eq 0 ] || { echo "KIWI build failed; see $LOG" >&2; exit 1; }

ISO="$(find "$TARGET" -name '*.iso' -print -quit)"
[ -n "$ISO" ] || { echo "KIWI build produced no ISO in $TARGET" >&2; exit 1; }
mkdir -p "$OUTDIR"
cp -f "$ISO" "$OUTDIR/$ISO_NAME"
( cd "$OUTDIR" && sha256sum "$ISO_NAME" | tee "$ISO_NAME.sha256" )
echo "ISO: $OUTDIR/$ISO_NAME (volid $ISO_VOLID, profile $KIWI_PROFILE)"
echo "Untested until build/test-iso-vm.sh or a manual VM boots it."
