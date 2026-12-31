# Pendo Linux 2.1 — Feature Matrix (Audit)

Source of truth for Pendo 2.1 completeness. Audit performed 2026-12-31.
ISO baseline: CI run `52904146291` (Fedora 45 COSMIC KIWI, `pendo-linux-2.1-x86_64.iso`, SHA-256 verified).
Status values: Tested / Implemented but untested / Partial / Not started / Blocked.

Legend for columns: Source = exists in repo; ISO = installed in the built ISO; Functional = verified working (runtime evidence).

## A. Pendo branding

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| OS identity (`/usr/lib/os-release`, ID=pendo) | Yes | Yes | Not tested | pendo-release RPM built & installed in KIWI build (run 52904146291) | Runtime verification; `/etc/fedora-release` still reports Fedora |
| Boot branding (Plymouth) | Partial | No (integration added) | No | Script rewritten in Plymouth script language; plymouthd.conf added; pendo-defaults now integrated into KIWI build | Build + boot verification pending |
| GRUB theme | No | No | No | Not present in repo | Design and package |
| Login screen branding | No | No | No | No Pendo GDM/COSMIC greeter config | Configure COSMIC/greeter branding |
| COSMIC desktop defaults | Partial | No | No | D10 requires cosmic-config RON files; repo has GNOME dconf instead | Replace dconf with `/usr/share/cosmic/...` RON defaults |
| Wallpaper and icons | Yes (pendo-defaults) | No (integration added) | No | pendo-wallpaper.webp, pendo-logo.svg in pendo-defaults; pendo-defaults now integrated into KIWI build | COSMIC wallpaper config + build verification pending |
| Fastfetch | Yes | No (integration added) | No | config.jsonc (now valid JSONC); pendo-ansi.txt; pendo-defaults integrated into KIWI build | Build verification + config schema validation pending |
| Installer branding | No | No | No | Anaconda branding not customised; pendo-live.ks includes Fedora workstation ks | Customise Anaconda product name/logo; window title "Welcome to Pendo Linux" |

## B. Installer

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Pendo-branded installer | No | N/A | No | No Anaconda branding changes | Branding work |
| UEFI/GPT | Partial | N/A | No | pendo-install.ks uses `bootloader --location=mbr` (KNOWN-ISSUES 9) | Fix UEFI bootloader; test BIOS and UEFI |
| Disk selection | Yes | N/A | No | pendo-install.ks requires `pendo.disk=` and `pendo.erase=YES` | Test on hardware |
| Filesystem config | Partial | N/A | No | ext4 /boot, XFS on LVM in install ks; D5 wants Btrfs default | Align with Fedora Btrfs default |
| Optional LVM/encryption | Partial | N/A | No | LVM present; encryption not configured | Add encryption option |
| Network handling | Yes | N/A | No | `network --bootproto=dhcp` | Test |
| Installation progress | Fedora default | N/A | No | Anaconda default | Branding |
| Error handling | Partial | N/A | No | %pre aborts with messages | Test |
| Successful install workflow | No | N/A | No | No install tested | VM/hardware test |

## C. OOBE

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Welcome to Pendo | Partial | No | No | gnome-initial-setup vendor.conf skips software/goa only | Custom welcome text not supported via vendor.conf; need COSMIC/initial-setup branding |
| Language and region | Fedora default | No | No | gnome-initial-setup | Test |
| Keyboard | Fedora default | No | No | | Test |
| Network setup | Fedora default | No | No | | Test |
| User account setup | Fedora default | No | No | `rootpw --lock`, firstboot enabled | Test; avoid duplicate accounts |
| Privacy settings | No | No | No | | Implement |
| Initial system config | Partial | No | No | dconf defaults (GNOME) | COSMIC config |
| Completion and cleanup | Fedora default | No | No | | Test |

## D. Pendo Update

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Pendo branding | Partial | No | No | usr/share desktop entry says "Pendo Update Centre" (old name); appdata prototype | Rename to "Pendo Update"; use existing fork |
| Fedora DNF5 integration | No (in OS repo) | No | No | pendo-update-check prototype is bash/Python with 3 verified bugs (KNOWN-ISSUES 10) | Adapt zakriya1364/pendo-update-manager fork to Fedora/DNF5 |
| Package update discovery | Prototype only | No | No | usr/bin/pendo-update-check (WIP, not packaged) | Implement in fork |
| Package installation | No | No | No | Prototype does not install | Implement |
| GitHub Releases integration | Prototype only | No | No | Prototype queries GitHub API with bugs | Implement in fork |
| Stable/testing channels | Prototype only | No | No | Prototype filters channels | Implement |
| Update history | No | No | No | | Implement |
| Preferences | No | No | No | | Implement |
| Notifications | No | No | No | | Implement |
| Signature/checksum validation | No | No | No | Prototype verifies by text matching (insecure) | Proper verification |
| Error handling | Prototype only | No | No | | Implement |
| RPM packaging | No | No | No | pendo-update-manager is separate repo, not packaged | Package as RPM, add to ISO |
| Inclusion in ISO | No | No | No | Not in pendo-payload.ks or KIWI | Add to KIWI package list |

Note: The mandated fork https://github.com/zakriya1364/pendo-update-manager was not inspected in this audit (separate repo). Inspect before implementation.

## E. Exam Mode

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Dedicated exam environment | No | No | No | No package; pendo-exam.desktop referenced in dconf favorite-apps but file absent | Threat model first; implement with systemd/Polkit/SELinux/USBGuard |
| Actual restrictions | No | No | No | WIP usr/bin/pendo-exam-mode (branch wip/reviewed-2.1-scripts) is false security (KNOWN-ISSUES 2) | Do not ship WIP script |
| Student account isolation | No | No | No | | Design |
| USB policy | Partial | No | No | usbguard installed; example conf in pendo-defaults | Design policy |
| Network restrictions | No | No | No | | Design |
| Persistence/recovery | No | No | No | | Design |
| Administrator controls | No | No | No | | Design |
| Reboot/crash behaviour | No | No | No | | Test |

## F. Classroom Hub

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Classroom creation/management | WIP only | No | No | usr/bin/pendo-classroom-hub (branch wip/...) has invalid SQL, no auth (KNOWN-ISSUES 3) | Evaluate Kolibri; fix or replace |
| Student management | WIP only | No | No | Hardcoded student_id=1 | Fix |
| SQLite database | WIP only | No | No | DB in /etc | Fix location/migrations |
| Migrations | No | No | No | | Implement |
| Recovery | No | No | No | | Implement |
| Workflows | No | No | No | | Implement |
| Integration with educational software | No | No | No | | Design |

## G. Administrator tools

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Exam session management | No | No | No | | Build on Polkit |
| Student account management | No | No | No | | Implement |
| USB policies | Partial | No | No | usbguard example conf | Implement |
| System diagnostics | Partial | No | No | pendo-lab-reset, htop etc. | Implement console |
| Logs | Partial | No | No | systemd journals | Implement viewer |
| Classroom administration | No | No | No | | Implement |
| Update channel management | No | No | No | | Implement |

## H. Educational applications

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| Application set | Yes (pendo-payload.ks) | No | No | pendo-payload.ks lists libreoffice, gcompris, stellarium, etc. (GNOME-oriented) | pendo-payload.ks is NOT used by KIWI path; KIWI uses Fedora COSMIC package set. Decide which apps belong in COSMIC image; add to KIWI package lists or a Pendo comps group |
| Launch in COSMIC | Not tested | No | No | No COSMIC runtime test | Test |

Note: The KIWI build uses Fedora's COSMIC package set, which includes its own app selection. Pendo's educational app list is only in the unused legacy kickstart payload.

## I. Security and reliability

| Feature | Source | ISO | Functional | Evidence | Missing work |
|---|---|---|---|---|---|
| SELinux enforcing | Yes | Yes (inherited) | Not tested | pendo-payload post checks SELINUX=enforcing; Fedora default enforcing | Verify in booted VM |
| Firewall | Yes | Yes (inherited) | Not tested | `firewall --enabled` in install ks; Fedora default | Verify runtime |
| Polkit permissions | No | No | No | | Implement for admin tools |
| Multi-user isolation | No | No | No | | Design |
| Secure update verification | No | No | No | | Implement in Pendo Update |
| Service permissions | Partial | Partial | Not tested | systemd units in pendo-defaults (not installed in ISO) | Install pendo-defaults in ISO |
| Recovery mechanisms | Partial | No | No | Btrfs snapshot procedure documented (D5), not tested | Test |
| No unnecessary background services | Partial | Yes (inherited) | Not tested | pendo services conditionally enabled | Review |

## Cross-cutting: what is actually in the ISO

The KIWI build installs:
- Fedora 45 COSMIC base package set (from Fedora's COSMIC-Live profile).
- `pendo-release` (replaces `fedora-release-cosmic`) — OS identity only.
- `fedora-release-common` (preserved) — presets, issue files, swidtag, macros, CPE, dnf defaults.

It does NOT install (as of last verified build 52904146291):
- `pendo-defaults` (branding, wallpaper, plymouth, fastfetch, dconf, systemd units, scripts) — integration into KIWI build added in Milestone 1; pending a fresh ISO build.
- The `pendo-payload.ks` educational application set — the KIWI path does not consume kickstarts.
- `pendo-update-check` desktop entry / prototype — not packaged.
- Pendo Update (separate repo, not packaged).
- Exam Mode, Classroom Hub, admin tools — not implemented/packaged.

## Why the current ISO lacks planned functionality
The KIWI integration (commit 69081a9) only swapped the release package (`fedora-release-cosmic` -> `pendo-release`) and added the local RPM repo. It did not add `pendo-defaults`, the educational app payload, or any Pendo application packages to the image. The legacy `pendo-payload.ks` is not consumed by the KIWI path. Therefore the ISO is Fedora COSMIC plus Pendo identity.

## Implementation order (recommended)
1. Add `pendo-defaults` and a Pendo package group to the KIWI COSMIC image (branding, wallpaper, plymouth, fastfetch, systemd units, scripts).
2. Convert GNOME dconf defaults to COSMIC cosmic-config RON files (D10).
3. Rewrite Plymouth script in Plymouth script language (KNOWN-ISSUES 11).
4. Anaconda installer branding ("Welcome to Pendo Linux").
5. OOBE/first-boot branding and account flow.
6. Adapt pendo-update-manager fork to Fedora/DNF5 + GitHub Releases; package and add to ISO.
7. Exam Mode threat model + implementation.
8. Classroom Hub (evaluate Kolibri).
9. Admin tools console.
10. Educational app selection for COSMIC image.
11. Security/runtime verification in VM.
12. Hardware testing.

## Existing projects to reuse
- Fedora KIWI descriptions (image build) — already used.
- gnome-initial-setup (OOBE) — reuse, brand via vendor.conf where supported.
- Kolibri (Classroom Hub) — evaluate before building custom.
- USBGuard, SELinux, firewalld, NetworkManager, Polkit — use existing mechanisms.
- Linux Mint Update Manager fork (pendo-update-manager) — adapt, do not recreate.
- COSMIC cosmic-config (desktop defaults) — use supported mechanism.

## What is required before school-ready
- Runtime verification of install, OOBE, desktop, updates, exam mode, classroom hub on VM and reference hardware (HP EliteDesk 800 G1).
- Signed repositories and RPM verification.
- Verified recovery (Btrfs snapshot restore).
- Documentation and release notes.
- Owner approvals (licensing, signing keys, publishing).
