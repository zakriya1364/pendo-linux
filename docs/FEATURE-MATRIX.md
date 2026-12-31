# Pendo Linux 2.1 — Feature Matrix (Audit)

Source of truth for Pendo 2.1 completeness. Audit performed 2026-12-31.
ISO baseline: CI run `52913026355` (Fedora 45 COSMIC KIWI, `pendo-linux-2.1-x86_64.iso`, SHA-256 98fdb1ec0fa13bf5ef67815e1f850b8a9e81e4262ca2eec0ec7a0ee7bbf213f4).
Status values: Tested / Implemented but untested / Partial / Not started / Blocked.

Legend for columns: Source = exists in repo; ISO = installed in the built ISO; Functional = verified working (runtime evidence).

## A. Pendo branding

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| OS identity (`/usr/lib/os-release`, ID=pendo) | Yes | Yes | Not tested | pendo-release RPM built & installed in KIWI build (run 52913026355); provides fedora-release-cosmic=45, pendo-release=2.1-1.fc45 | Runtime check in booted VM |
| Release/logo package replacement | Yes | Yes | Not tested | pendo-release built & installed in run 52913026355; preserves fedora-release-common | Runtime check |
| Plymouth theme (pendo) | Yes | Yes (files built, theme selection via %post) | Not tested | pendo-defaults builds /usr/share/plymouth/themes/pendo/logo.png; %post runs plymouth-set-default-theme pendo; dracut includes plymouth module; %post execution not confirmed in logs | Boot verification; visual check |
| Plymouth initramfs inclusion | Yes | Yes (dracut module) | Not tested | dracut[I]: "Including module: plymouth" in iso-build.log run 52913026355 | Boot verification |
| Fastfetch branding | Yes | Yes (files built) | Not tested | pendo-defaults includes fastfetch config in files; built in run 52913026355 | Runtime check on COSMIC VM |
| Wallpaper (pendo-default.webp) | Yes | Yes (files built) | Not tested | pendo-defaults installs /usr/share/backgrounds/pendo/pendo-default.webp; built in run 52913026355 | Runtime check |
| Logo (pendo-logo.svg, pendo-logo.png) | Yes | Yes (files built) | Not tested | pendo-defaults installs /usr/share/icons/hicolor/scalable/apps/pendo-logo.svg and plymouth logo.png; built in run 52913026355 | Runtime check |

## B. Package groups

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| pendo-package-groups.xml | Yes | Not used by KIWI | Not tested | File exists at packages/pendo-package-groups.xml; defines pendo-base, pendo-desktop, pendo-education, pendo-exam, pendo-hub; KIWI uses @cosmic-desktop-environment instead | pendo-base resolution not verified; decide whether to use comps in KIWI |
| pendo-base group resolution | No | No | Not tested | Not verified against logs or repodata | Verify package resolution; integrate into KIWI if needed |

## C. COSMIC desktop defaults

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| COSMIC config via cosmic-config RON | Not started | No | No | Fedora 45 uses cosmic-config for COSMIC desktop settings; RON format in /usr/share/cosmic/... | Investigate RON format; create Pendo config files |

## D. Installer

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Installer branding | Not started | No | No | No installer branding files | Design + package |
| Unattended install (pendo-install.ks) | Partial | Yes (exists) | Not tested | pendo-install.ks exists; uses bootloader --location=mbr with reqpart; UEFI path unverified | Fix UEFI bootloader; test BIOS and UEFI |

## E. System

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| SELinux enforcing | Yes | Yes (build fails if not enforcing) | Tested | CI run 52913026355 build fails if SELinux not enforcing | getenforce check in booted VM |
| Firewalld default | Partial | Yes (package installed) | Not tested | firewalld package in bootstrap install | Runtime check in VM |
| Btrfs default + snapshot recovery | Not started | No | No | Fedora Btrfs layout available; recovery method proposed but not tested | Test in VM |
| GRUB theme and Pendo entries | Not started | No | No | No GRUB theme package | Design + package |

## F. Update system

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| pendo-update-check prototype | Partial | No (not in ISO) | Not tested | 3 verified bugs; committed on pendo-2.1-dev | Fix bugs or replace |
| pendo-updates signed repo | Blocked | No | No | Empty repo; no signing | Owner decision on signing key and hosting |
| pendo-update-manager | Blocked | No | No | Linux Mint fork (APT-only) | Decide replace vs rebase |

## Verified CI runs
- `52904146291` — full workflow on commit `6648f5e`: success; artifact `pendo-linux-iso`. <https://github.com/zakriya1364/pendo-linux/actions/runs/52904146291>
- `52913026355` — full workflow on commit `472aab4`: success; artifact `pendo-linux-iso` (3.3 GB, SHA-256 verified). <https://github.com/zakriya1364/pendo-linux/actions/runs/52913026355>
