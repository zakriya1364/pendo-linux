# Pendo Linux — Known Issues

Open defects and limitations. Update as items are fixed or found.

## Critical
1. `usr/bin/pendo-update-check` (uncommitted) fakes Polkit authorization: any non-empty password passes. It also installs an arbitrary RPM from GitHub Releases and "verifies" the signature by text matching (`DSA signature` / `GPG`). It must not be packaged or shipped.
2. `usr/bin/pendo-update-check` runs a top-level Python heredoc with empty stdin under `set -e` and calls a missing `parse_github_releases.py`. It cannot run as written.
3. `usr/bin/pendo-exam-mode` gives a false sense of security. It uses non-existent GNOME keys and user-db dconf locks; it cannot block terminals, virtual consoles, USB, network or reboots, and does not work on COSMIC.
4. `usr/bin/pendo-classroom-hub` contains invalid SQL (`CREATE TABLE IF EXISTS assignments`), references missing columns, hardcodes `student_id = 1`, stores its DB in `/etc`, and has no authentication or migrations.

## High
5. Platform mismatch: repository builds Fedora 44 + GNOME while the brief requires Fedora 45 + COSMIC.
6. `build/build-iso.sh` fetches fedora-kickstarts at build time from an unpinned third-party mirror with fallback; builds are not reproducible and depend on a third party.
7. `pendo-updates` is empty; there is no signed repository, no repository metadata signing, and no stable/testing promotion path.
8. `pendo-update-manager` is an untouched Linux Mint `mintupdate` fork (APT/Debian). It has no Pendo or DNF5 code.
9. No VM boot, install or runtime test in CI. A built ISO has not been proven to boot.
10. `installer/kickstart/pendo-install.ks` uses `bootloader --location=mbr` with `reqpart`; UEFI install path and Secure Boot are unverified.

## Medium
11. Plymouth theme is never selected as the initramfs theme; `pendo.script` uses a Python `plymouth.*` API that the script plugin does not provide.
12. No `/etc/os-release` branding, no release/logo package replacement, no GRUB theme, no installer branding.
13. No `LICENSE` file in any repository; artwork and audio provenance unverified.
14. Reports (`2.1-README.md`, `PENDO-LINUX-2.1-PREPARATION-REPORT-CORRECTED.md`) claim features that are absent from the tree (e.g. DNF5 repo config).
15. Stray duplicate workflow at `.pendingo/.github/workflows/pendo-2.1-iso-build.yml` outside git; invalid `github-script` API.
16. Two CI workflows disagree on branch/triggers and both target Fedora 44.
17. Shared-computer privacy and session isolation are not implemented.
18. Uncommitted working-tree files (`pendo-exam-mode`, `pendo-classroom-hub`, modified `pendo-update-check`, `build/inspect/`, `__pycache__`) are not built or tested by CI. `build/inspect/` is a vendored copy of upstream kickstarts (large, unmaintained here).

## Low
19. CI uploads artifacts without GPG signing or provenance.
20. Wallpaper is 960x720 (4:3); brief expects modern widescreen.
21. No COSMIC accessibility audit.
