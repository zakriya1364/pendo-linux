# Pendo Linux — Status

Read at the start of every session. Update after every step.
Status values: tested, implemented but untested, partial, not started, blocked.

Last updated: 2026-12-31 (CI run 52913026355 inspected; pendo-defaults and pendo-release built and installed in KIWI ISO per logs; Plymouth dracut module included; ISO SHA-256 verified. Full ISO not downloaded; some verifications require ISO inspection or runtime test. New CI inspection workflow added: build/inspect-image.sh and pendo-image-inspection.txt artifact will be generated in next run.)

## Branch and work state
- `main`: Pendo 2.0 baseline (Fedora 44 GNOME), kept stable.
- `pendo-2.1-dev`: development branch. Current Head includes audit docs and CI fix.
- `wip/reviewed-2.1-scripts` (`0cc7929`): uncommitted reviewed work preserved (unsafe update/exam/hub scripts). **Do not merge** into `main` or `pendo-2.1-dev`.
- Generated files `build/inspect/` and `usr/bin/__pycache__/` are untracked and excluded.

| Feature | Status | Next step |
|---|---|---|
| Fedora 44 GNOME live ISO in CI | tested | Replace with Fedora 45 COSMIC via KIWI |
| Fedora 45 base | tested | Preflight, RPM and KIWI COSMIC ISO build succeeded in run 52913026355. Boot/install test still manual |
| COSMIC desktop base | tested | Pinned Forge `f45` commit `daf3593`; `build/build-iso-kiwi.sh` profile `COSMIC-Live` succeeded in CI run `52913026355`. Boot/install still manual on physical hardware |
| VM boot and install test | not started | Deferred by owner: no VM/QEMU tests in CI. Manual boot/install test on physical hardware at the end. |
| `/etc/os-release` Pendo identity | implemented but untested | `packages/pendo-release` preserves `fedora-release-common` and replaces only identity packages; built and installed in KIWI ISO in run `52913026355`. Runtime identity verification pending |
| Release/logo package replacement | implemented but untested | `pendo-release` built and installed in the KIWI COSMIC ISO in run `52913026355` (pendo-release + fedora-release-common both present). Runtime verification pending |
| GRUB theme and Pendo entries | not started | Design + package |
| Plymouth theme | partial | Rewrite `pendo.script` in script-plugin language; select in initramfs; dracut includes plymouth module in CI run 52913026355; %post scriptlet exists but execution not confirmed in logs; new CI inspection will verify theme files in image root and initramfs |
| COSMIC desktop defaults | not started | Use cosmic-config RON files in `/usr/share/cosmic/...`, not dconf |
| Installer branding | not started | Customize installer text/logo |
| Fastfetch branding | implemented but untested | Verify on COSMIC VM |
| Live ISO kickstart (lorax) | partial | `build/build-iso.sh` now uses authoritative Forge spin-kickstarts source and fails closed (no f44/f45 branch); Fedora 45 COSMIC uses `build/build-iso-kiwi.sh` |
| CI image inspection | implemented but untested | New `build/inspect-image.sh` script and `pendo-image-inspection.txt` artifact will verify image root contents in next CI run. Currently no runtime evidence. |
| Unattended install (`pendo-install.ks`) | partial | Fix UEFI bootloader; test BIOS and UEFI |
| Legacy BIOS support statement | not started | Decide and document |
| Secure Boot with Pendo firmware entry | not started | Verify Fedora signed chain; document |
| Mass deployment with unique identities | partial | Add hostname/identity handling |
| Committed `pendo-update-check` prototype | partial | Fix 3 verified bugs or replace with DNF5/Polkit manager |
| WIP `pendo-update-check` | blocked | Keep on WIP branch; do not ship |
| `pendo-updates` signed repo | blocked | Needs owner decision on signing key and hosting |
| `pendo-update-manager` | blocked | Linux Mint fork is APT-only; decide replace vs rebase |
| Stable/testing signed channels | partial | GitHub tag filter only; no signing |
| Local school mirror | not started | Document and test |
| Exam Mode | not started | Write threat model before any code; do not use WIP script |
| Classroom Hub | partial | WIP only; fix SQL, auth, DB location, migrations; package |
| Administration console | not started | Build on systemd/Polkit |
| SELinux enforcing | tested | Build fails if not enforcing; CI run 52913026355 enforces SELinux |
| Firewalld default | partial | Runtime check in VM |
| Signed packages and repo metadata | not started | Sign repo in `pendo-updates` |
| USBGuard policy | partial | Design exam-mode policy and test |
| Web filtering (optional) | not started | Propose school-controlled option |
| Session isolation on shared PCs | not started | Design with COSMIC and PAM |
| Educational apps set | partial | Verify on COSMIC |
| Accessibility audit for COSMIC | not started | Audit and report gaps |
| Btrfs default + snapshot recovery | not started | Use Fedora Btrfs layout; back up root snapshot, /boot, EFI and /home; test restoring a writable copy of the snapshot after a failed upgrade in a VM |
| Documentation set | partial | Fill guides as features land |

## Verified CI runs
- `49089217665` — last ISO build (Fedora 44 GNOME), success; kickstarts `f43` @ `d1bbfe1` from AlmaLinux mirror. <https://github.com/zakriya1364/pendo-linux/actions/runs/49089217665>
- `52685150072` — preflight + RPM build passed after CI tool fix (Fedora 44). <https://github.com/zakriya1364/pendo-linux/actions/runs/52685150072>
- `52688019336` — preflight + RPM passed in Fedora 45 after base bump (ISO job cancelled; kickstart not yet COSMIC). <https://github.com/zakriya1364/pendo-linux/actions/runs/52688019336>
- `52690718354` — pinned KIWI COSMIC-Live ISO build succeeded in 24m21s on Fedora 45 container; commit `e66cc91`; artifact `pendo-linux-iso-kiwi` (ISO `pendo-linux-2.1-x86_64.iso`, volid `Fedora-CSMC-Live-45`). <https://github.com/zakriya1364/pendo-linux/actions/runs/52690718354>
- `52904146291` — full workflow on commit `6648f5e`: source verification, preflight, RPM build (pendo-defaults and pendo-release inspected), KIWI COSMIC ISO build (25m33s) and artifact verification all succeeded; artifact `pendo-linux-iso`. <https://github.com/zakriya1364/pendo-linux/actions/runs/52904146291>
- `52913026355` — full workflow on commit `472aab4`: source verification, preflight (PREFLIGHT OK), RPM build (pendo-defaults 2.1-1.fc45 and pendo-release 2.1-1.fc45 built; provides/requires verified), KIWI COSMIC ISO build (31m) and artifact verification succeeded; artifact `pendo-linux-iso`. <https://github.com/zakriya1364/pendo-linux/actions/runs/52913026355>
- Upcoming: CI workflow updated to include `build/inspect-image.sh` step that generates `pendo-image-inspection.txt` artifact with full image root verification. Not yet run.
- `52913026355` — full workflow on commit `472aab4`: source verification, preflight (PREFLIGHT OK), RPM build (pendo-defaults 2.1-1.fc45 and pendo-release 2.1-1.fc45 built; provides/requires verified), KIWI COSMIC ISO build (31m) and artifact verification succeeded; artifact `pendo-linux-iso` (3.3 GB, SHA-256 98fdb1ec...). pendo-defaults installed at [697/785] (301.5 KiB), pendo-release at [22/785] (496.0 B). Plymouth dracut module included. <https://github.com/zakriya1364/pendo-linux/actions/runs/52913026355>
