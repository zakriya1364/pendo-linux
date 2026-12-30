# Pendo Linux — Known Issues

Open defects and limitations. Update as items are fixed or found.
Do not close an item only because its documentation changed.

## Critical
1. WIP `usr/bin/pendo-update-check` (branch `wip/reviewed-2.1-scripts`, `0cc7929`): fakes Polkit authorization (any non-empty `zenity --password` value passes), installs an arbitrary RPM from GitHub Releases, verifies signature by text matching (`DSA signature`/`GPG`), top-level Python heredoc with empty stdin, calls missing `parse_github_releases.py`. Must not be packaged or shipped.
2. WIP `usr/bin/pendo-exam-mode`: false security. Uses non-existent GNOME key `org.gnome.shell disabled-apps`, user-db dconf locks, cannot block terminals, TTYs, USB, network or reboot, and does not work on COSMIC.
3. WIP `usr/bin/pendo-classroom-hub`: invalid SQL (`CREATE TABLE IF EXISTS assignments`), missing columns (`started_at`, `is_active`), hardcoded `student_id = 1`, DB in `/etc`, no auth, no migrations.

## High
4. Platform mismatch: builds Fedora 44 GNOME; brief requires Fedora 45 COSMIC. Fedora 45 repos and COSMIC ISO exist.
5. Old lorax ISO build uses kickstarts from an unpinned third-party mirror and cannot build f44/f45; last build used `f43` commit `d1bbfe1`. `build/build-iso.sh` now fails for Fedora 45 as required. New KIWI build pins Forge `f45` commit `daf3593`; its CI result is tracked in STATUS.md.
6. `pendo-updates` is empty; no signed repo, no metadata signing, no stable/testing promotion.
7. `pendo-update-manager` is an untouched Linux Mint `mintupdate` fork (APT/Debian).
8. No VM boot, install or runtime test in CI. No built ISO is proven to boot.
9. `pendo-install.ks` uses `bootloader --location=mbr` with `reqpart`; UEFI install path and Secure Boot unverified.
10. Committed `pendo-update-check` prototype has 3 verified bugs: stable returns oldest release (v2.0 from [v2.2,v2.1,v2.0]); testing skips pre-release-tagged releases (v2.3-testing returns none); HTTP 404 JSON object raises `AttributeError`.

## Medium
11. Plymouth theme is never selected as the initramfs theme; `pendo.script` uses a Python `plymouth.*` API the script plugin does not provide.
12. `/etc/os-release` branding and a `pendo-release` package now exist (implemented but untested); GRUB theme and installer branding still absent. `pendo-release` now preserves `fedora-release-common` and only replaces Fedora identity packages, so presets, issue files, swidtag, macros, CPE and dnf defaults are kept. `/etc/fedora-release` still reports Fedora via common's `/usr/lib/fedora-release`.
13. No `LICENSE` file in any repo; artwork and audio provenance unverified.
14. Reports (`2.1-README.md`, preparation report) claim features absent from the tree.
15. Stray duplicate workflow `.pendingo/.github/workflows/pendo-2.1-iso-build.yml` outside git; invalid API usage. pagure.io is retired; its kiwi-descriptions copy is stale and not used.
16. Two in-tree workflows disagree on branch refs/triggers and both target Fedora 44.
17. Shared-computer privacy and session isolation not implemented.
18. Generated/vendored files (`usr/bin/__pycache__/`, `build/inspect/`) remain untracked in the working tree.
19. `system-upgrade` has no rollback; recovery method (Btrfs pre-upgrade snapshot of root plus /boot, EFI and /home backups, then restore a writable copy of the snapshot) is proposed but not tested. Status: not started until a failed upgrade is recovered in a VM.

## Medium
23. `pendo-release` RPM has not been built or install-tested locally (no `rpmbuild`, `dnf`, or container runtime in this environment). Static checks only: tarball layout, symlink targets, spec fields, bash syntax. CI (Fedora 45) must validate metadata, file list, dependencies, repo metadata and an install dry run.

## Low
20. CI containers run as root; artifacts are not GPG signed or provenance-checked.
21. Wallpaper is 960x720 (4:3).
22. No COSMIC accessibility audit.

## Preserved WIP (do not merge into main or pendo-2.1-dev)
- Branch `wip/reviewed-2.1-scripts` at `0cc7929` holds the reviewed uncommitted scripts after a clean secret scan. Excludes generated files and vendored kickstarts.
