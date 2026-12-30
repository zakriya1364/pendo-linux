# Pendo Linux — Status

Read at the start of every session. Update after every step.
Status values: tested, implemented but untested, partial, not started, blocked.

Last updated: 2026-12-30 (audit corrections applied; Phase 2 step 1: Fedora 45 CI validation passed).

## Branch and work state
- `main`: Pendo 2.0 baseline (Fedora 44 GNOME), kept stable.
- `pendo-2.1-dev`: development branch. Current Head includes audit docs and CI fix.
- `wip/reviewed-2.1-scripts` (`0cc7929`): uncommitted reviewed work preserved (unsafe update/exam/hub scripts). **Do not merge** into `main` or `pendo-2.1-dev`.
- Generated files `build/inspect/` and `usr/bin/__pycache__/` are untracked and excluded.

| Feature | Status | Next step |
|---|---|---|
| Fedora 44 GNOME live ISO in CI | tested | Replace with Fedora 45 COSMIC via KIWI |
| Fedora 45 base | partial | Preflight + RPM pass in Fedora 45 (`93da085`, run 52688019336); ISO kickstart still GNOME/f43 |
| COSMIC desktop base | not started | Next: pin `fedora-kiwi-descriptions` `COSMIC-Live` profile (rawhide/main `4aec82e`; no f45 branch yet) |
| VM boot and install test | not started | Add QEMU job to CI |
| `/etc/os-release` Pendo identity | not started | Add `pendo-release` package (COSMIC based) |
| Release/logo package replacement | not started | Build `pendo-release` |
| GRUB theme and Pendo entries | not started | Design + package |
| Plymouth theme | partial | Rewrite `pendo.script` in script-plugin language; select in initramfs |
| COSMIC desktop defaults | not started | Use cosmic-config RON files in `/usr/share/cosmic/...`, not dconf |
| Installer branding | not started | Customize installer text/logo |
| Fastfetch branding | implemented but untested | Verify on COSMIC VM |
| Live ISO kickstart | tested | Replace with KIWI description; pin commit |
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
| Btrfs default + snapshot recovery | not started | Use Fedora Btrfs layout; test pre-upgrade snapshot restore in VM |
| Documentation set | partial | Fill guides as features land |

## Verified CI runs
- `49089217665` — last ISO build (Fedora 44 GNOME), success; kickstarts `f43` @ `d1bbfe1` from AlmaLinux mirror. <https://github.com/zakriya1364/pendo-linux/actions/runs/49089217665>
- `52685150072` — preflight + RPM build passed after CI tool fix (Fedora 44). <https://github.com/zakriya1364/pendo-linux/actions/runs/52685150072>
- `52688019336` — preflight + RPM passed in Fedora 45 after base bump (ISO job cancelled; kickstart not yet COSMIC). <https://github.com/zakriya1364/pendo-linux/actions/runs/52688019336>
