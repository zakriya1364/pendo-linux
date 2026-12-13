#!/bin/bash
# Builds pendo-defaults.rpm into a local repo and writes installer/kickstart/pendo-repo.ks.
set -euo pipefail
. "$(dirname "$0")/common.sh"
for c in rpmbuild createrepo_c tar; do
  command -v "$c" >/dev/null || { echo "Missing: $c (dnf install rpm-build createrepo_c)"; exit 1; }
done
# Ensure an SVG->PNG converter is available for the Plymouth logo.
if ! command -v rsvg-convert >/dev/null 2>&1 && \
   ! command -v convert >/dev/null 2>&1 && \
   ! command -v magick >/dev/null 2>&1; then
  dnf -y install ImageMagick librsvg2-tools
fi
PKG="$ROOT/packages/pendo-defaults"
TOP="$WORK/rpmbuild"; rm -rf "$TOP"; mkdir -p "$TOP"/{SOURCES,SPECS,BUILD,RPMS,SRPMS}
S="$WORK/src/pendo-defaults-2.1"; rm -rf "$WORK/src"; mkdir -p "$S/assets"
cp -a "$PKG/root" "$S/root"
cp "$ROOT/branding/pendo-wallpaper.webp" "$ROOT/branding/pendo-logo.svg" "$S/assets/"
tar -C "$WORK/src" -czf "$TOP/SOURCES/pendo-defaults-2.1.tar.gz" pendo-defaults-2.1
rpmbuild --define "_topdir $TOP" -ba "$PKG/pendo-defaults.spec"
REPO="$ROOT/build/repo"; rm -rf "$REPO"; mkdir -p "$REPO"
cp "$TOP"/RPMS/noarch/pendo-defaults-*.rpm "$REPO/"
createrepo_c "$REPO"
printf 'repo --name=pendo --baseurl=file://%s --cost=50\n' "$REPO" > "$KSDIR/pendo-repo.ks"
echo "Local repo ready: $REPO"
