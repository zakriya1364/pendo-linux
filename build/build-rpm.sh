#!/bin/bash
# Builds pendo-defaults and pendo-release RPMs into a local repo and writes
# installer/kickstart/pendo-repo.ks.
set -euo pipefail
. "$(dirname "$0")/common.sh"
for c in rpmbuild createrepo_c tar; do
  command -v "$c" >/dev/null || { echo "Missing: $c (dnf install rpm-build createrepo_c)"; exit 1; }
done
# Ensure an SVG->PNG converter is available for the Plymouth logo (pendo-defaults).
if ! command -v rsvg-convert >/dev/null 2>&1 && \
   ! command -v convert >/dev/null 2>&1 && \
   ! command -v magick >/dev/null 2>&1; then
  dnf -y install ImageMagick librsvg2-tools
fi

REPO="$ROOT/build/repo"; rm -rf "$REPO"; mkdir -p "$REPO"

# --- pendo-defaults ---------------------------------------------------------
PKG="$ROOT/packages/pendo-defaults"
TOP="$WORK/rpmbuild-pendo-defaults"; rm -rf "$TOP"; mkdir -p "$TOP"/{SOURCES,SPECS,BUILD,RPMS,SRPMS}
S="$WORK/src/pendo-defaults-2.1"; rm -rf "$WORK/src/pendo-defaults-2.1"; mkdir -p "$S/assets"
cp -a "$PKG/root" "$S/root"
cp "$ROOT/branding/pendo-wallpaper.webp" "$ROOT/branding/pendo-logo.svg" "$S/assets/"
tar -C "$WORK/src" -czf "$TOP/SOURCES/pendo-defaults-2.1.tar.gz" pendo-defaults-2.1
rpmbuild --define "_topdir $TOP" -ba "$PKG/pendo-defaults.spec"
cp "$TOP"/RPMS/noarch/pendo-defaults-*.rpm "$REPO/"

# --- pendo-release -----------------------------------------------------------
PKG2="$ROOT/packages/pendo-release"
TOP2="$WORK/rpmbuild-pendo-release"; rm -rf "$TOP2"; mkdir -p "$TOP2"/{SOURCES,SPECS,BUILD,RPMS,SRPMS}
S2="$WORK/src/pendo-release-2.1"; rm -rf "$S2"; mkdir -p "$S2"
cp -a "$PKG2/root" "$S2/root"
tar -C "$WORK/src" -czf "$TOP2/SOURCES/pendo-release-2.1.tar.gz" pendo-release-2.1
rpmbuild --define "_topdir $TOP2" -ba "$PKG2/pendo-release.spec"
cp "$TOP2"/RPMS/noarch/pendo-release-*.rpm "$REPO/"

createrepo_c --groupfile "$ROOT/packages/pendo-package-groups.xml" "$REPO"
printf 'repo --name=pendo --baseurl=file://%s --cost=50\n' "$REPO" > "$KSDIR/pendo-repo.ks"
echo "Local repo ready: $REPO"
