# Pendo Linux — Status

Read at the start of every session. Update after every step.
Status values: tested, implemented but untested, partial, not started, blocked.

Last updated: 2026-12-30 (pendo-release reworked to preserve fedora-release-common; KIWI COSMIC integration added; CI run 52729324480: preflight and RPM build succeeded; ISO build failed on pre-existing missing f45 kickstart branch).

## Branch and work state
- `main`: Pendo 2.0 baseline (Fedora 44 GNOME), kept stable.
- `pendo-2.1-dev`: development branch. Current Head includes audit docs and CI fix.
- `wip/reviewed-2.1-scripts` (`0cc7929`): uncommitted reviewed work preserved (unsafe update/exam/hub scripts). **Do not merge** into `main` or `pendo-2.1-dev`.
- Generated files `build/inspect/` and `usr/bin/__pycache__/` are untracked and excluded.

| Feature | Status | Next step |
|---|---|---|
| Fedora 44 GNOME live ISO in CI | tested | Replace with Fedora 45 COSMIC via KIWI |
| Fedora 45 base | partial | Preflight + RPM pass in Fedora 45 (run 52688019336). Pinned KIWI COSMIC-Live ISO build succeeded in run 52690718354. Boot test still manual |
| COSMIC desktop base | implemented but untested | Pinned Forge `f45` commit `daf3593`; `build/build-iso-kiwi.sh` profile `COSMIC-Live` succeeded in CI run `52690718354`. Boot/install still manual on physical hardware |
| VM boot and install test | not started | Deferred by owner: no VM/QEMU tests in CI. Manual boot/install test on physical hardware at the end. |
| `/etc/os-release` Pendo identity | implemented but untested | `packages/pendo-release` now preserves `fedora-release-common` and replaces only identity packages; payload and KIWI COSMIC path install it; CI RPM build succeeded in run `52729324480` |
| Release/logo package replacement | partial | `pendo-release` package corrected and added to `pendo-payload.ks`; not yet proven installed in a built ISO |
| GRUB theme and Pendo entries | not started | Design + package |
| Plymouth theme | partial | Rewrite `pendo.script` in script-plugin language; select in initramfs |
| COSMIC desktop defaults | not started | Use cosmic-config RON files in `/usr/share/cosmic/...`, not dconf |
| Installer branding | not started | Customize installer text/logo |
| Fastfetch branding | implemented but untested | Verify on COSMIC VM |
| Live ISO kickstart (lorax f43) | partial | `build/build-iso.sh` now fails unless exact `f45` branch exists (tested: fails for 45). New builds use `build/build-iso-kiwi.sh` |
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
| SELinux enforcing | implemented but untested | Build fails if not enforcing; check `getenforce` in a booted VM |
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
