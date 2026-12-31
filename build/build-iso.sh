#!/bin/bash
# Builds the live ISO. Run as root INSIDE a disposable Fedora VM whose release
# equals PENDO_FEDORA (livemedia-creator --no-virt uses the host's anaconda).
# Never run this on your everyday machine.
set -euo pipefail
. "$(dirname "$0")/common.sh"

[ "$(id -u)" -eq 0 ] || { echo "Run as root in the build VM: sudo $0"; exit 1; }
. /etc/os-release
[ "${ID:-}" = fedora ] && [ "${VERSION_ID:-}" = "$PENDO_FEDORA" ] || {
  echo "Build host is ${PRETTY_NAME:-unknown}; must be Fedora $PENDO_FEDORA (set PENDO_FEDORA to match)."; exit 1; }
for c in livemedia-creator ksflatten ksvalidator git rpmbuild createrepo_c; do
  command -v "$c" >/dev/null || { echo "Missing: $c. Install: dnf install lorax-lmc-novirt pykickstart git rpm-build createrepo_c"; exit 1; }
done
[ "${PENDO_CONFIRM:-}" = yes ] || { echo "This installs a system inside loop devices on this host. Re-run with PENDO_CONFIRM=yes inside the build VM."; exit 1; }

"$ROOT/build/preflight.sh"
"$ROOT/build/build-rpm.sh"

KS="$WORK/ks"; rm -rf "$KS"; mkdir -p "$KS"

# --- Fedora kickstarts ------------------------------------------------------
# pagure.io is retired. The authoritative copy now lives on Fedora Forge as
# releng/spin-kickstarts (mirrored at git.almalinux.org/srbala, which stops at
# f43). Fedora moved image definitions to KIWI for Fedora 42+, so no f44/f45
# kickstart branch exists. This script only accepts the EXACT f$PENDO_FEDORA
# branch. If that branch does not exist, the build must fail: no fallback to an
# older release or to main/rawhide. Fedora 45 COSMIC uses build/build-iso-kiwi.sh.
# Authoritative Fedora source: Forge spin-kickstarts. pagure.io is retired and
# its copy (mirrored at git.almalinux.org/srbala) stops at f43; Fedora moved
# image definitions to KIWI for Fedora 42+, so no f44/f45 kickstart branch
# exists. This list keeps the legacy lorax path on the authoritative source;
# Fedora 45 COSMIC builds use build/build-iso-kiwi.sh instead.
KS_REPO_URLS=(
  "https://forge.fedoraproject.org/releng/spin-kickstarts.git"
)

select_ks_ref() {
  local url="$1" target="$2" heads exact
  heads="$(timeout 60 git ls-remote --heads "$url" 2>/dev/null | sed 's#.*refs/heads/##' || true)"
  [ -n "$heads" ] || return 1
  exact="f${target}"
  printf '%s\n' "$heads" | grep -qx "$exact" || return 1
  printf '%s\n' "$exact"
}

KSREF=""; KSURL=""
for url in "${KS_REPO_URLS[@]}"; do
  if ref="$(select_ks_ref "$url" "$PENDO_FEDORA")"; then
    echo "Fetching fedora-kickstarts branch $ref from $url"
    rm -rf "$KS/upstream"
    if timeout 300 git clone --depth 1 --branch "$ref" "$url" "$KS/upstream" 2>&1; then
      KSREF="$ref"; KSURL="$url"; break
    fi
    rm -rf "$KS/upstream"
    if timeout 300 git clone --branch "$ref" "$url" "$KS/upstream" 2>&1; then
      KSREF="$ref"; KSURL="$url"; break
    fi
  else
    echo "ERROR: no Fedora kickstart branch f${PENDO_FEDORA} at $url" >&2
  fi
done

if [ -z "$KSREF" ]; then
  echo "ERROR: no Fedora kickstart branch f${PENDO_FEDORA} found." >&2
  echo "       Tried: ${KS_REPO_URLS[*]}" >&2
  echo "       Refusing to fall back to an older branch or main/rawhide." >&2
  echo "       Fedora 42+ images are built with KIWI, not kickstarts; for Fedora 45 COSMIC use build/build-iso-kiwi.sh." >&2
  exit 1
fi
echo "Using fedora-kickstarts $KSREF (commit $(git -C "$KS/upstream" rev-parse --short HEAD)) from $KSURL"

cp "$KS"/upstream/*.ks "$KS"/
# Fedora's live-workstation kickstart redefines the root partition that
# fedora-live-base.ks already defines. Drop the base definition, increase the
# workstation root to 12288 MiB (the full educational payload needs the room)
# and make the filesystem type explicit. Without this, ksvalidator fails on the
# duplicate / and the live transaction can run out of space.
sed -i -E '/^[[:space:]]*part[[:space:]]+\/[[:space:]]/d' "$KS/fedora-live-base.ks"
sed -i -E 's/^(part[[:space:]]+\/[[:space:]]+--size)[[:space:]]+8576[[:space:]]*$/\1 12288 --fstype ext4/' "$KS/fedora-live-workstation.ks"
# Fedora 44's anaconda refuses the historical `rootpw --lock --iscrypted locked`
# form: it tries to install the literal string as a crypt hash and aborts at
# "Creating users". `rootpw --lock` is the canonical locked-root directive and
# needs no password argument (pykickstart allows it since F8).
sed -i -E 's/^[[:space:]]*rootpw[[:space:]].*$/rootpw --lock/' "$KS/fedora-live-base.ks"
cp "$KSDIR"/pendo-live.ks "$KSDIR"/pendo-payload.ks "$KSDIR"/pendo-repo.ks "$KS"/
( cd "$KS" && ksflatten -v "F$PENDO_FEDORA" -c pendo-live.ks -o flat-pendo-live.ks && ksvalidator -v "F$PENDO_FEDORA" flat-pendo-live.ks )

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$ROOT/build/out/$STAMP"          # livemedia-creator requires that this does NOT exist yet
mkdir -p "$ROOT/build/out" "$ROOT/build/logs" "$WORK/tmp"
livemedia-creator \
  --ks "$KS/flat-pendo-live.ks" \
  --no-virt --make-iso --iso-only \
  --project "Pendo Linux" --releasever "$PENDO_FEDORA" \
  --volid "Pendo-2.1-x86_64" --iso-name "pendo-linux-2.1-x86_64.iso" \
  --resultdir "$OUT" --tmp "$WORK/tmp" \
  --logfile "$ROOT/build/logs/livemedia-$STAMP.log"

( cd "$OUT" && sha256sum pendo-linux-2.1-x86_64.iso | tee pendo-linux-2.1-x86_64.iso.sha256 )
echo "ISO: $OUT/pendo-linux-2.1-x86_64.iso  (untested until booted in QEMU/KVM)"
