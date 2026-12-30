# Pendo Linux — Roadmap

Work proceeds in order. A phase ends only when its exit condition is shown.

## Phase 1 — Audit (baseline complete)
- Deliverables: `docs/AUDIT.md`, `docs/AUDIT.txt`, `docs/AUDIT-CORRECTIONS.md`, `docs/STATUS.md`, `docs/DECISIONS.md`, `docs/KNOWN-ISSUES.md`.
- Exit: corrected baseline committed on `pendo-2.1-dev`. Unsafe WIP kept on `wip/reviewed-2.1-scripts`.

## Phase 2 — Foundation
1. Replace the lorax/f43 kickstart path with Fedora's KIWI descriptions for Fedora 45 COSMIC (`COSMIC-Live` profile), pinned to a commit.
2. Build in CI inside a Fedora 45 container and keep the ISO artifact.
3. Add `pendo-release` package (COSMIC-based; `/etc/os-release` with `ID=pendo`, `ID_LIKE=fedora`, Fedora `VERSION_ID` preserved).
4. Boot and install test is manual on physical hardware at the end (no VM/QEMU test in CI, per owner).
5. Use Fedora default Btrfs layout for installed systems; add the pre-upgrade snapshot recovery proposal test.
- Exit: clean CI build produces a Fedora 45 COSMIC ISO; owner boots and installs it on physical hardware.

## Phase 3 — Branding
GRUB, Plymouth (script plugin language), cosmic-greeter/login, installer, COSMIC defaults via cosmic-config RON files, artwork.
- Exit: every boot-to-desktop screen is checked in a VM, again after an update.

## Phase 4 — Core apps
Pendo Welcome, Update Centre, Classroom Hub, administration.
- Exit: each drives real system services end to end.

## Phase 5 — School features
Exam Mode threat model first, then systemd/Polkit/SELinux/USBGuard/firewalld/NetworkManager enforcement; USB policy.
- Exit: attack tests run, results match the threat model.

## Phase 6 — Quality
Reference hardware (4th-gen i5, 8 GB, SSD), HDD, security, performance, update and recovery testing (including pre-upgrade Btrfs snapshot restore).
- Exit: no known critical defects.

## Phase 7 — Release
Signed ISO checksum, release notes, known issues, package list, guides.
- Exit: a new person builds and installs from the documentation.
