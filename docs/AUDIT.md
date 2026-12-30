# Pendo Linux — Phase 1 Audit

Date: 2026-12-30. Scope: `pendo-linux`, `pendo-updates`, `pendo-update-manager`.
Nothing was removed or replaced to produce this audit.

Status vocabulary used in this project: **tested**, **implemented but untested**, **partial**, **not started**, **blocked**.

## 1. Current architecture and dependencies

### pendo-linux (source of truth for the OS)
- Default branch `main` = Pendo 2.0 (commit `2239c63`). Development branch `pendo-2.1-dev` (commit `8435288`).
- Base: Fedora 44, GNOME 50, Dash to Dock. Not Fedora 45 and not COSMIC.
- Build: `build/build-iso.sh` fetches an upstream `fedora-kickstarts` branch, flattens `installer/kickstart/pendo-live.ks` (includes `fedora-live-workstation.ks`, `pendo-repo.ks`, `pendo-payload.ks`), then runs `livemedia-creator --no-virt` inside a Fedora 44 container.
- Package: `packages/pendo-defaults` (noarch RPM) ships branding, GNOME dconf defaults, systemd helpers, Plymouth theme files.
- Apps in the tree are **not packaged**: `usr/bin/pendo-update-check`, `usr/bin/pendo-exam-mode`, `usr/bin/pendo-classroom-hub` are outside the RPM source tree and the spec does not install them.
- The `pendo-update-check` change and the `pendo-exam-mode` / `pendo-classroom-hub` files are **uncommitted** in the working tree, so CI never builds or tests them.
- CI: `.github/workflows/pendo-2.1-iso-build.yml` (manual dispatch) and `.github/workflows/preflight.yml` (push to main, PR, dispatch). A stray duplicate workflow exists at `.pendingo/.github/workflows/` outside any git repo; it is broken (`ctx.*` is not a valid `github-script` API).
- Last run `49089217665` (2026-12-13) finished green: preflight, RPM, ISO build and checksum verification. It produced a 3.5 GB `pendo-linux-2.1-x86_64.iso`. **No VM boot or install test exists in CI.**

### pendo-updates
- Public repository with remote configured, but **empty**: no commits, no files, no branches with content.

### pendo-update-manager
- Unmodified fork of `linuxmint/mintupdate` (default branch `master`). It is APT/dpkg/Debian based. No Pendo code, no Fedora/DNF5 support.

### Dependency picture
- `pendo-linux` currently does **not** depend on `pendo-updates` or `pendo-update-manager`.
- `pendo-update-check` inside `pendo-linux` talks directly to the GitHub Releases API of `pendo-linux` and calls `dnf5` locally. That is a second, parallel update path and duplicates the intended Update Manager role.

## 2. Feature inventory

| Area | Item | Status | Evidence / note |
|---|---|---|---|
| Base OS | Fedora 44 GNOME live ISO build in CI | tested | Run 49089217665, 2026-12-13; checksum verified |
| Base OS | Fedora 45 base | not started | Repo targets F44 only |
| Base OS | COSMIC desktop Spin base | not started | Kickstart includes Fedora Workstation GNOME |
| Base OS | VM boot + install test | not started | No test job in CI |
| Identity | `/etc/os-release` branding (`ID=pendo`, `ID_LIKE=fedora`) | not started | No override; system reports Fedora |
| Identity | Fedora logo/release package replacement | not started | Not present |
| Branding | Wallpaper + logo assets | partial | `branding/pendo-wallpaper.webp` (960x720, 4:3), `pendo-logo.svg` |
| Branding | GRUB theme / Pendo boot entries | not started | Not present |
| Branding | Plymouth theme | partial | Files exist; `pendo.script` uses a Python `plymouth.*` API that the Plymouth script plugin does not provide; theme not selected in initramfs; never booted |
| Branding | Login/desktop branding (GNOME currently) | partial | dconf defaults only; must move to COSMIC config |
| Branding | Installer branding | not started | Not present |
| Branding | Fastfetch config | implemented but untested | Packaged; not rendered |
| Installer | Live ISO kickstart | tested | Flattened and built in CI |
| Installer | Unattended lab install (`pendo-install.ks`) | partial | Uses `bootloader --location=mbr` with `reqpart`; UEFI path unverified |
| Installer | Legacy BIOS support statement | not started | Not documented |
| Installer | UEFI Secure Boot with Pendo firmware entry | not started | Not present |
| Installer | Unattended mass deployment with unique identities | partial | Disk must be named; no hostname/identity logic |
| Update Centre | `pendo-update-check` | partial | Uncommitted; not packaged; see security defects |
| Update Centre | `pendo-updates` signed repo / metadata | blocked | Repo empty; no hosting, no signing key (needs owner approval) |
| Update Centre | `pendo-update-manager` DNF5 backend | blocked | Upstream is APT-only; no Pendo implementation |
| Update Centre | Polkit authorization | not started | `polkit_authorize` is fake (see §4) |
| Update Centre | Stable/testing channels | partial | Channel filter on GitHub tags only; no signed promotion |
| Update Centre | History, restart notice, offline updates | not started | Not present |
| Update Centre | Local mirror for schools | not started | Not present |
| Exam Mode | Enforcement | not started | Script only toggles GNOME gsettings; no real restriction |
| Classroom Hub | Local app + SQLite | partial | Uncommitted, broken SQL, no auth, no migrations |
| Administration | School IT console / config management | not started | Not present |
| Security | SELinux enforcing | tested | Build `%post` fails if not enforcing; not runtime-tested |
| Security | Firewalld default | partial | Kickstart `firewall --enabled`; no runtime test |
| Security | Signed packages / repos | not started | `gpgcheck` not configured for Pendo repo |
| Security | No exposed secrets | tested | History scan found only `secrets.GITHUB_TOKEN` references |
| Security | USBGuard policy | partial | Installed, disabled; example rules only |
| Security | Web filtering | not started | Not present |
| Security | Session isolation on shared PCs | not started | Not present |
| Apps | Educational set in payload | partial | Built into ISO successfully; never launched |
| Accessibility | Orca installed | partial | No COSMIC accessibility audit |
| Docs | STATUS / DECISIONS / KNOWN-ISSUES | tested | Added in this audit |
| Docs | Architecture, admin, security, release docs | not started | Only scattered reviews exist |

## 3. Broken, incomplete, duplicated and obsolete parts

1. **Wrong platform against the brief**: Fedora 44 + GNOME instead of Fedora 45 + COSMIC. This is an architectural mismatch, not a polish gap.
2. **Second update manager**: `pendo-update-check` in `pendo-linux` duplicates the Update Manager responsibility, is not packaged, and is unsafe (below).
3. **`pendo-update-manager` is not a Pendo project**: untouched Linux Mint APT tool. Keeping it as-is would violate the "reuse Fedora/DNF5" and "no second manager" rules. Rebase/replace decision is recorded in `DECISIONS.md`.
4. **`pendo-updates` is empty** while `2.1-README.md` says DNF5 repo config exists; no `pendo-repo` config was committed.
5. **`pendo-classroom-hub`**: `CREATE TABLE IF EXISTS assignments` is invalid SQL, code references columns that do not exist (`started_at`, `a.is_active`), hardcodes `student_id = 1`, stores the DB in `/etc` (not writable by non-root), has no roles/auth and no schema migrations.
6. **`pendo-exam-mode`**: relies on non-existent `org.gnome.shell disabled-apps`, `dconf lock` on the user database (not enforceable), and cannot work on COSMIC. It gives a false impression of security.
7. **Plymouth script**: written in Python against a non-existent `plymouth.*` API. The script plugin has its own language and callback dispatcher. The theme is not configured as the initramfs theme, so it is likely never shown.
8. **Stray `.pendingo/.github/workflows/`**: duplicate, outside git, invalid `github-script` usage.
9. **`build-iso.sh` fetches kickstarts at build time** from an unpinned third-party mirror and retries from pagure; not reproducible and a supply-chain risk.
10. **`preflight.yml` and `pendo-2.1-iso-build.yml` disagree**: one triggers on `main`, the other hardcodes `ref: pendo-2.1-dev`; both target F44.
11. **Report files claim features that do not exist** (e.g. "DNF5 repository configuration", "Plymouth theme corrected"); treat `2.1-README.md` and the preparation report as historical notes only.
12. **`LicenseRef-Pendo`** is used everywhere but no `LICENSE` file exists in any repository.

## 4. Technical and security risks

- **Critical — fake authorization**: `pendo-update-check:polkit_authorize` accepts any non-empty password typed into `zenity --password` and never verifies it. It breaks "never fake a feature" and "no plain-text credentials". Also `polkit-agent-helper --user 0` is not an authorization API.
- **Critical — unsafe update path**: the script downloads an arbitrary RPM asset from GitHub Releases and runs `dnf5 install` on it. Signature "verification" greps for the text `DSA signature` / `GPG`. It does not check the signing key, digest algorithm or repository metadata.
- **High — inline Python executed at start**: the top-level heredoc `python3 <<'PYTHON_HELPER_EOF'` runs immediately with empty stdin under `set -e`, so the script cannot start; `parse_release` calls `parse_github_releases.py`, which does not exist.
- **High — fake Exam Mode**: cannot survive reboot, cannot block terminals, virtual console switches, USB or network. It must not ship until rebuilt against systemd/Polkit/SELinux/USBGuard/firewalld.
- **High — unpinned upstream kickstarts** in `build-iso.sh` (supply chain, non-reproducible builds).
- **Medium — UEFI install path**: `bootloader --location=mbr` in `pendo-install.ks`; Secure Boot with Pendo branding is not addressed.
- **Medium — shared-computer privacy**: restore/privacy defaults exist in GNOME dconf, but no per-session isolation and the desktop is changing to COSMIC anyway.
- **Medium — no license file**; artwork and audio provenance unclear (5 audio files are described as "not approved" and are absent from the tree).
- **Low — CI builds as non-root in Fedora container with `--privileged`**, artifacts unverified beyond sha256; no `gpg` signing or provenance.
- **Secrets**: no secrets were found in git history. History earlier published build logs into GitHub issues using `GITHUB_TOKEN`; the current workflows use default read permission.
- **Obsolete**: GNOME/Dash-to-Dock defaults will be dead code under COSMIC; `gnome-initial-setup` vendor config must be replaced by a Pendo Welcome app.

## 5. Proposed architecture and decisions

See `docs/DECISIONS.md` for the full decisions with alternatives and reasons. Summary:

- Traditional Fedora RPM + DNF5 system; no image-based OS.
- Desktop: COSMIC only. Start from Fedora's COSMIC Spin kickstart/package set.
- Target Fedora 45 (verify 45 repos and COSMIC Spin availability first in CI).
- Build: keep `livemedia-creator` (no-virt) in a Fedora container until Fedora 45 is validated; compare with `kiwi` then. Pin upstream kickstarts by commit and vendor required snippets in-repo.
- Updates: one manager. `pendo-updates` hosts signed RPM repositories (`pendo-stable`, `pendo-testing`) with `gpgcheck=1`. Update Manager is a thin GUI over `dnf5daemon-server` / DNF5 offline updates with Polkit. Delete or replace the Linux Mint fork.
- No Pendo code calls `dnf` for privileged actions; privileged operations live in a small Polkit-authorized helper.
- Identity: `pendo-release` package owns `/etc/os-release` (`ID=pendo`, `ID_LIKE=fedora`), preserves Fedora `VERSION_ID` for repository resolution, plus Pendo logo/release packages.
- Branding as packages: `pendo-branding` (GRUB, Plymouth, icons, wallpaper), `pendo-defaults` (COSMIC dconf/config, apps, services), `pendo-welcome`, `pendo-update-manager`, `pendo-exam-mode`, `pendo-classroom-hub`.
- Recovery: keep Fedora rescue boot entry, previous kernel, and `system-upgrade` rollback guidance; document school backup via `pendo-home-backup`.

## 6. Prioritized roadmap

| # | Phase | Work | Depends on | Exit condition |
|---|---|---|---|---|
| 1 | Audit | This document + STATUS/DECISIONS/KNOWN-ISSUES | — | Committed and pushed |
| 2 | Foundation | Move to Fedora 45; replace GNOME kickstart/payload with COSMIC Spin base; commit CMake/script checks; keep CI build green | 1 | CI builds ISO from Fedora 45 + COSMIC |
| 3 | Foundation | CI: VM boot + install smoke test (QEMU, `qemu-system-x86_64` in workflow), ISO checksum artifact | 2 | Boot-to-desktop log from CI |
| 4 | Foundation | Pin upstream kickstarts; add `pendo-release` package with `os-release` | 2 | `cat /etc/os-release` shows Pendo in VM |
| 5 | Branding | Plymouth (real script plugin language), GRUB theme + Pendo entries, COSMIC defaults, installer text | 2,4 | Screens checked in VM, patched after update |
| 6 | Update Centre | `pendo-updates` signed repo layout + testing/stable promotion workflow | Owner approval for signing key | `dnf` installs a signed Pendo package from the repo |
| 7 | Update Centre | Replace `pendo-update-check` with DNF5/Polkit backend (`pendo-update-manager` rebased or new) | 6 | End-to-end update in VM |
| 8 | Core apps | Pendo Welcome (COSMIC-native), Classroom Hub with migrations and real auth, admin tool | 4 | Each drives real system services |
| 9 | School features | Exam Mode threat model, then systemd/Polkit/SELinux/USBGuard/firewalld/NetworkManager enforcement; USB policy | 8 | Attack tests recorded |
| 10 | Quality | Reference hardware (i5 4th gen, 8 GB) benchmark vs stock Fedora COSMIC; HDD test; security review | 2–9 | Budgets met, no critical defects |
| 11 | Release | Signed ISO checksum, release notes, known issues, package list, full docs | 10 | New person builds and installs from docs |

## Immediate next steps (small, verifiable)
1. Commit these docs on `pendo-2.1-dev` and validate through the existing GitHub Actions workflow.
2. Do not package or ship the uncommitted update/exam/hub scripts; keep them out of ISO payload.
3. Next code step: set `PENDO_FEDORA=45` support and switch kickstart base to COSMIC, verified by CI build + boot smoke test.
