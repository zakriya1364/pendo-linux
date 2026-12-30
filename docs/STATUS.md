# Pendo Linux — Status

Read this file at the start of every session. Update it after every step.
Status values: tested, implemented but untested, partial, not started, blocked.

Last updated: 2026-12-30 (Phase 1 audit complete).

| Feature | Status | Next step |
|---|---|---|
| Fedora 44 GNOME live ISO in CI | tested | Replace with Fedora 45 + COSMIC |
| Fedora 45 base | not started | Check Fedora 45 repo/kickstart in CI |
| COSMIC desktop base | not started | Use Fedora COSMIC Spin inputs |
| VM boot and install test | not started | Add QEMU job to CI |
| `/etc/os-release` Pendo identity | not started | Add `pendo-release` package |
| Release/logo package replacement | not started | Build `pendo-release` |
| GRUB theme and Pendo entries | not started | Design + package |
| Plymouth theme | partial | Rewrite `pendo.script` in script-plugin language; select in initramfs |
| COSMIC wallpaper/desktop defaults | not started | Replace GNOME dconf defaults |
| Installer branding | not started | Customize Anaconda/COMSIC installer text and logo |
| Fastfetch branding | implemented but untested | Verify on COSMIC VM |
| Live ISO kickstart | tested | Migrate to F45 COSMIC base |
| Unattended install (`pendo-install.ks`) | partial | Fix UEFI bootloader; test BIOS and UEFI |
| Legacy BIOS support statement | not started | Decide and document |
| Secure Boot with Pendo firmware entry | not started | Verify Fedora signed chain; document |
| Mass deployment with unique identities | partial | Add hostname/identity handling |
| Update Centre app | partial | Remove fake Polkit/update code; rebuild on DNF5 daemon |
| `pendo-updates` signed repo | blocked | Needs owner decision on signing key and hosting |
| `pendo-update-manager` | blocked | Linux Mint fork is APT-only; decide replace vs rebase |
| Stable/testing signed channels | partial | GitHub tag filter only; no signing |
| Local school mirror | not started | Document and test |
| Exam Mode | not started | Write threat model before any code |
| Classroom Hub | partial | Fix SQL, auth, DB location, migrations; package |
| Administration console | not started | Build on systemd/Polkit |
| SELinux enforcing | tested | Runtime check in VM |
| Firewalld default | partial | Runtime check in VM |
| Signed packages and repo metadata | not started | Sign repo in `pendo-updates` |
| USBGuard policy | partial | Design exam-mode policy and test |
| Web filtering (optional) | not started | Propose school-controlled option |
| Session isolation on shared PCs | not started | Design with COSMIC and PAM |
| Educational apps set | partial | Verify on COSMIC |
| Accessibility audit for COSMIC | not started | Audit and report gaps |
| Documentation set | partial | Fill guides as features land |
