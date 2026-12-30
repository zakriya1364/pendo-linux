# Pendo Linux — Roadmap

Work proceeds in order. A phase ends only when its exit condition is shown.

## Phase 1 — Audit (this step)
- Deliverables: `docs/AUDIT.md`, `docs/STATUS.md`, `docs/DECISIONS.md`, `docs/KNOWN-ISSUES.md`.
- Exit: written and committed. No code removed or replaced.

## Phase 2 — Foundation
1. Verify Fedora 45 packages and COSMIC Spin kickstart inputs in GitHub Actions.
2. Switch base from Fedora 44 GNOME to Fedora 45 COSMIC.
3. Add `pendo-release` package (`/etc/os-release`, `ID=pendo`, `ID_LIKE=fedora`, keep Fedora `VERSION_ID`).
4. Pin upstream kickstart inputs by URL + commit; stop fetching unpinned branches.
5. Add QEMU boot + install smoke test to CI.
- Exit: clean CI build produces ISO that boots to COSMIC in a VM.

## Phase 3 — Branding
GRUB, Plymouth (script plugin), login/greeter, installer, COSMIC defaults, artwork.
- Exit: every boot-to-desktop screen is checked in a VM, again after an update.

## Phase 4 — Core apps
Pendo Welcome, Update Centre, Classroom Hub, administration.
- Exit: each drives real system services end to end.

## Phase 5 — School features
Exam Mode threat model first, then enforcement; school configuration; USB policy.
- Exit: attack tests run, results match the threat model.

## Phase 6 — Quality
Reference hardware (4th-gen i5, 8 GB, SSD), HDD, security, performance, update, recovery.
- Exit: no known critical defects.

## Phase 7 — Release
Signed ISO checksum, release notes, known issues, package list, guides.
- Exit: a new person builds and installs from the documentation.
