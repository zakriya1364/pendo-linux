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
# The historical pagure.io/fedora-kickstarts repository is a retired static
# archive (pagure.io was sunset in 2026) and it never gained an f44 branch:
# Fedora moved image definitions to kiwi after f43. We therefore ask for the
# exact f$PENDO_FEDORA branch, and only if it does not exist fall back to the
# newest fNN release branch that is NOT newer than the target. Any other
# mismatch is a hard failure - we never silently jump to main/rawhide.
KS_REPO_URLS=(
  "https://git.almalinux.org/srbala/fedora-kickstarts.git"
  "https://pagure.io/fedora-kickstarts.git"
)

select_ks_ref() {
  local url="$1" target="$2" heads exact best n
  heads="$(timeout 60 git ls-remote --heads "$url" 2>/dev/null | sed 's#.*refs/heads/##' || true)"
  [ -n "$heads" ] || return 1
  exact="f${target}"
  if printf '%s\n' "$heads" | grep -qx "$exact"; then
    printf '%s\n' "$exact"
    return 0
  fi
  best=""
  for n in $(printf '%s\n' "$heads" | grep -E '^f[0-9]+$' | sed 's/^f//' | sort -n); do
    [ "$n" -le "$target" ] && best="$n"
  done
  [ -n "$best" ] || return 1
  printf 'f%s\n' "$best"
}

KSREF=""; KSURL=""
for url in "${KS_REPO_URLS[@]}"; do
  if ref="$(select_ks_ref "$url" "$PENDO_FEDORA")"; then
    if [ "$ref" != "f${PENDO_FEDORA}" ]; then
      echo "WARNING: upstream branch f${PENDO_FEDORA} not found at $url" >&2
      echo "WARNING: using newest compatible release branch $ref instead." >&2
    fi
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
    echo "WARNING: no Fedora kickstart release branch (fNN <= f${PENDO_FEDORA}) at $url" >&2
  fi
done

if [ -z "$KSREF" ]; then
  echo "ERROR: unable to fetch a Fedora kickstart branch compatible with Fedora $PENDO_FEDORA." >&2
  echo "       Tried: ${KS_REPO_URLS[*]}" >&2
  echo "       Refusing to fall back to main/rawhide; fix the source or pin a branch." >&2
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
