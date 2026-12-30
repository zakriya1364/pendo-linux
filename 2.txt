# Pendo Linux — Phase 1 Audit (corrected baseline)

Date: 2026-12-30. Scope: `pendo-linux`, `pendo-updates`, `pendo-update-manager`.
This version corrects the first audit after review. The first version is replaced.
Nothing was removed or replaced to produce this audit.

Status values: **tested**, **implemented but untested**, **partial**, **not started**, **blocked**.

## 0. State separation

### Committed on `pendo-2.1-dev`
- Audit docs: `1c298fa`, CI workflow fix: `6b7a13a`.
- `usr/bin/pendo-update-check` is the **committed prototype** (first added in `578b441`). It only reads GitHub Releases and shows Zenity dialogs. It has **no password check, no Polkit code and no dnf5 install**. Confirmed with:
  `git show pendo-2.1-dev:usr/bin/pendo-update-check` (124 lines).
- The committed prototype has three verified bugs (section 3a).

### Uncommitted working-tree work (preserved, unsafe)
- Modified `usr/bin/pendo-update-check`, new `usr/bin/pendo-exam-mode`, new `usr/bin/pendo-classroom-hub`.
- These are the files that contain the fake password check, the dnf5 install path, the fake Exam Mode and the broken Classroom Hub.
- They are preserved only on branch `wip/reviewed-2.1-scripts`, commit `0cc7929`, after a secret scan (no credentials found; only the literal string `zenity --password`).
- `build/inspect/` (vendored upstream kickstarts) and `usr/bin/__pycache__/` are excluded and left untracked.
- The WIP branch must not be merged into `main` or `pendo-2.1-dev`.

### Phase 2 started after corrections
- `93da085` moved declared base and CI containers to Fedora 45; preflight + RPM build passed in run `52688019336` (<https://github.com/zakriya1364/pendo-linux/actions/runs/52688019336>). ISO payload is still the GNOME/f43 kickstart; the COSMIC KIWI switch is the next step.

### Proposed changes
- Everything described in `docs/DECISIONS.md` and `docs/ROADMAP.md` is a proposal unless the status file says otherwise.

## 1. Current architecture and dependencies

### pendo-linux
- Default branch `main` = Pendo 2.0 (`2239c63`). Development branch `pendo-2.1-dev` (current head; see `git log`).
- Base: Fedora 44, GNOME 50, Dash to Dock. Not Fedora 45 and not COSMIC.
- Build: `build/build-iso.sh` fetches an upstream `fedora-kickstarts` branch, flattens `installer/kickstart/pendo-live.ks` (includes `fedora-live-workstation.ks`, `pendo-repo.ks`, `pendo-payload.ks`), then runs `livemedia-creator --no-virt` as root inside a Fedora 44 container in GitHub Actions.
- The last ISO build (run `49089217665`, <https://github.com/zakriya1364/pendo-linux/actions/runs/49089217665>) used:
  - kickstarts branch `f43`, commit `d1bbfe1211ead018371627991c529b4910f1bbd1`, from `https://git.almalinux.org/srbala/fedora-kickstarts.git` (evidence: `iso-build.log` lines 150–152 of artifact `iso-build-log`).
  - It produced `pendo-linux-2.1-x86_64.iso`, sha256 `4ebe9e6e557ff60ad2590b98c12a9f653755ddb46a762213afea89dc2accddce`.
  - No VM boot or install test exists in CI.
- Package `packages/pendo-defaults` (noarch RPM) ships GNOME dconf defaults, wallpaper, Plymouth files, helper units. It does not install the update/exam/hub scripts.
- CI: `.github/workflows/preflight.yml` (push to main, PR, dispatch) and `.github/workflows/pendo-2.1-iso-build.yml` (dispatch; hardcodes `ref: pendo-2.1-dev`). Both run as root in a Fedora container (no `user:` key, Fedora image default user is root; `build-iso.sh` also requires `id -u` = 0). The earlier "builds as non-root" claim was wrong and is removed.
- Preflight + RPM build verified green in run `52685150072` (<https://github.com/zakriya1364/pendo-linux/actions/runs/52685150072>) after fixing the missing `systemd-rpm-macros` BuildRequires install in the workflow.
- A stray duplicate workflow exists at `.pendingo/.github/workflows/` outside any git repo; it is invalid.

### pendo-updates
- Public repository, remote configured, **empty**. No commits, no files.

### pendo-update-manager
- Unmodified fork of `linuxmint/mintupdate`, default branch `master`. APT/dpkg/Debian only. No Pendo code, no DNF5 support.

### Dependency picture
- `pendo-linux` does not depend on `pendo-updates` or `pendo-update-manager` today.
- `pendo-update-check` (both prototype and WIP) talks directly to GitHub Releases of `pendo-linux`; it is a second, parallel update path and duplicates the Update Manager role.

## 2. Feature inventory

| Area | Item | Status | Evidence / note |
|---|---|---|---|
| Base OS | Fedora 44 GNOME live ISO in CI | tested | Run 49089217665; checksum verified |
| Base OS | Fedora 45 base | partial | Fedora 45 repos, metalinks and COSMIC Spin ISO exist. CI preflight + RPM pass in Fedora 45 (run 52688019336). Pinned KIWI COSMIC-Live ISO build succeeded in run 52690718354. Boot test still manual |
| Base OS | COSMIC desktop Spin base | implemented but untested | Pinned KIWI `COSMIC-Live` build succeeded in CI run 52690718354 (commit e66cc91). Boot/install test is manual on physical hardware |
| Base OS | VM boot + install test | not started | Deferred by owner: manual physical-hardware test at the end; no VM/QEMU test in CI |
| Identity | `/etc/os-release` Pendo identity | not started | No override; system reports Fedora |
| Identity | Release/logo package replacement | not started | Not present |
| Branding | Wallpaper + logo assets | partial | 960x720 (4:3) wallpaper, SVG logo |
| Branding | GRUB theme / Pendo entries | not started | Not present |
| Branding | Plymouth theme | partial | `pendo.script` uses a Python `plymouth.*` API the script plugin does not provide; theme not selected in initramfs; never booted |
| Branding | Desktop defaults | partial | GNOME dconf only; COSMIC must use cosmic-config (section 4b) |
| Branding | Installer branding | not started | Not present |
| Branding | Fastfetch config | implemented but untested | Packaged; not rendered |
| Installer | Live ISO kickstart | tested | Flattened and built in CI |
| Installer | Unattended install (`pendo-install.ks`) | partial | `bootloader --location=mbr` with `reqpart`; UEFI path unverified |
| Installer | Legacy BIOS support statement | not started | Not documented |
| Installer | Secure Boot with Pendo firmware entry | not started | Not present |
| Installer | Mass deployment with unique identities | partial | Disk must be named; no hostname/identity logic |
| Update Centre | Committed `pendo-update-check` prototype | partial | Verified bugs: picks oldest stable, testing skips pre-releases, crashes on API error object |
| Update Centre | WIP `pendo-update-check` | blocked | On `wip/reviewed-2.1-scripts` only; fake auth and unsafe install; do not ship |
| Update Centre | `pendo-updates` signed repo | blocked | Repo empty; no hosting, no signing key (owner decision) |
| Update Centre | `pendo-update-manager` DNF5 backend | blocked | Upstream APT-only; decide replace vs rebase |
| Update Centre | Polkit authorization | not started | Only fake code exists in WIP |
| Update Centre | Stable/testing signed channels | partial | GitHub tag filter only |
| Update Centre | History, restart notice, offline updates | not started | Not present |
| Update Centre | Local school mirror | not started | Not present |
| Exam Mode | Enforcement | not started | WIP script only toggles GNOME gsettings; not system enforcement |
| Classroom Hub | Local app + SQLite | partial | WIP only; broken SQL, no auth, no migrations |
| Administration | School IT console / fleet config | not started | Not present |
| Security | SELinux enforcing | implemented but untested | Build `%post` fails if `/etc/selinux/config` is not enforcing; never checked in a booted VM |
| Security | Firewalld default | partial | Kickstart `firewall --enabled`; no runtime test |
| Security | Signed packages / repos | not started | No `gpgcheck` for Pendo repo |
| Security | No exposed secrets | tested | History scan and WIP scan found only `secrets.GITHUB_TOKEN` references and the `zenity --password` call; no credentials |
| Security | USBGuard policy | partial | Installed, disabled; example rules only |
| Security | Web filtering | not started | Not present |
| Security | Session isolation on shared PCs | not started | Not present |
| Apps | Educational set in payload | partial | Built into ISO; never launched |
| Accessibility | COSMIC accessibility audit | not started | Orca only in old GNOME payload |
| Docs | STATUS / DECISIONS / KNOWN-ISSUES / AUDIT | tested | This baseline |
| Docs | Architecture, admin, security, release guides | not started | — |

## 3. Verified defects

### 3a. Committed prototype `usr/bin/pendo-update-check` (evidence: mocked curl/zenity in `/tmp/pendo-test`)
Test command: replace `curl` with a script that cats a mock JSON file and `zenity` with a no-op logger, run `bash /tmp/committed-update-check.sh --channel <ch>`.

1. **Stable picks the oldest release.** Mock input `[v2.2, v2.1, v2.0]` in GitHub's newest-first order. Code iterates `reversed(data)` and breaks at the first stable tag. Result observed: `Latest: v2.0`. Expected: `v2.2`.
2. **Testing channel skips pre-releases.** Mock input `v2.3-testing` with `"prerelease": true`. The `if release.get('prerelease') ...: continue` runs before the tag check. Result observed: no testing tag (script prints "No releases found for testing channel"). Expected: `v2.3-testing`, or an explicit policy that testing never uses pre-release flags.
3. **API error object crashes.** `fetch_releases` uses `curl -s` without `-f`, so HTTP 404 returns JSON `{"message":"Not Found"}` with exit 0. `reversed(data)` iterates dict keys (strings); `release.get` raises `AttributeError: 'str' object has no attribute 'get'`, exit 1. Observed exactly that traceback.

### 3b. Uncommitted / WIP files (branch `wip/reviewed-2.1-scripts` at `0cc7929`)
4. `pendo-update-check` (modified): fake Polkit authorization (any non-empty `zenity --password` value returns `AUTHORIZED_PASSWORD`), installs an arbitrary GitHub Releases RPM with `dnf5 install`, "verifies" signature by grepping for `DSA signature`/`GPG`, top-level Python heredoc with empty stdin, missing `parse_github_releases.py`.
5. `pendo-exam-mode`: uses non-existent `org.gnome.shell disabled-apps`, user-db `dconf lock`, cannot enforce on COSMIC, does not block terminals, TTYs, USB, network or reboot.
6. `pendo-classroom-hub`: invalid SQL `CREATE TABLE IF EXISTS assignments`, missing columns (`started_at`, `is_active`), hardcoded `student_id = 1`, DB in `/etc`, no auth, no migrations.

### 3c. Other repo defects
7. Platform mismatch: Fedora 44 + GNOME vs brief (Fedora 45 + COSMIC).
8. `build/build-iso.sh` fetches unpinned third-party kickstarts at build time (last build used `f43` from the AlmaLinux mirror because no `f44`/`f45` branch exists upstream).
9. Plymouth script language/API mismatch; theme not selected.
10. No `/etc/os-release` override, no GRUB theme, no installer branding, no Pendo repo, no `LICENSE`.
11. Duplicate out-of-tree workflow `.pendingo/.github/workflows/`; two in-tree workflows target Fedora 44 and hardcode branch refs differently.
12. Report files (`2.1-README.md`, preparation report) claim absent features.

## 4. Decisions (detailed in DECISIONS.md)

### 4a. Fedora 45 COSMIC image build inputs (D2 revisited)
Evidence gathered 2026-12-30 (pagure.io is retired; its copy is stale and not used):
- **Fedora 45 release exists.** `https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Spins/x86_64/iso/` lists `Fedora-COSMIC-Live-45-1.4.x86_64.iso`. `releases/45/` also has `COSMIC-Atomic/`. Fedora metalinks `fedora-45` and `updates-released-f45` return HTTP 200.
- **Fedora COSMIC packages exist in F45.** `cosmic-session` branch `f45` exists at src.fedoraproject.org (mdapi f45 shows `cosmic-session-1.10.0-2.fc45`); rawhide has 1.12.0. The spec requires `cosmic-session`'s COSMIC app set and `system-cosmic-config`.
- **KIWI descriptions are the Fedora path for COSMIC.** Source of truth: `https://forge.fedoraproject.org/releng/kiwi-descriptions.git`. It has an `f45` branch at commit `daf359394913068f4fc18a8b7aafc404caeb8257` (2026-09-18). That branch contains:
  - `components/desktops/cosmic.xml`: profile `COSMIC-Desktop`, group `cosmic-desktop-environment`.
  - `teams/cosmic.xml`: profiles `COSMIC-Live` (iso) and `COSMIC-Disk` (oem), bootstrap package `fedora-release-cosmic`.
  - `config.sh`: sets `livesys_session="cosmic"` for `*COSMIC*` live profiles.
- **`fedora-kickstarts` (lorax path) stops at `f43`.** The AlmaLinux mirror lists heads through `f43` plus `main` (pagure.io is retired). The old build silently fell back to `f43`. `build/build-iso.sh` now fails when no exact `f$PENDO_FEDORA` branch exists (tested: Fedora 45 fails, Fedora 43 returns `f43`). The lorax path cannot build Fedora 45 COSMIC.
- **Decision D2 corrected:** use Fedora's **KIWI descriptions** from Forge, branch `f45`, pinned commit `daf359394913068f4fc18a8b7aafc404caeb8257`, profile `COSMIC-Live`. Script: `build/build-iso-kiwi.sh`.

### 4b. COSMIC desktop defaults use cosmic-config, not dconf
Evidence:
- `pop-os/libcosmic`, `cosmic-config/src/lib.rs`: `Config::system(name, version)` finds system defaults with `xdg::BaseDirectories::with_prefix("cosmic").find_data_file(<name>/v<version>)` (XDG data dirs, normally `/usr/share/cosmic/<id>/v<N>/`). User values live under `$XDG_CONFIG_HOME/cosmic/...`. Values are RON files per key. `ConfigGet::get` falls back to the system default when no user override exists.
- Fedora `cosmic-session.spec` requires `system-cosmic-config` ("distribution extra desktop configuration ... fedora-like experience").
- Decision: Pendo ships desktop defaults as **cosmic-config RON files in `/usr/share/cosmic/...`** (via a Pendo package or a dependency on Fedora's `system-cosmic-config`), not GNOME dconf. The existing GNOME dconf file is dead under COSMIC and must be replaced, not ported.

### 4c. Filesystem and recovery (D5 corrected)
- **Fedora default filesystem is Btrfs** (with subvolumes). Evidence: Fedora kiwi `components/boot.xml` `BootDiskCore` uses `filesystem="btrfs" btrfs_root_is_subvolume="true"`, `fsmountoptions="x-systemd.growfs,compress=zstd:1"`, boot ext4, EFI partition 500 MB, GPT/UEFI. The live ISO itself is an erofs/dmsquash image.
- The current repo deviates: `build-iso.sh` forces the live root partition to `ext4`; `pendo-install.ks` uses XFS on LVM.
- **`dnf5 system-upgrade` has no rollback.** It replaces packages in place; there is no built-in snapshot or undo of the release upgrade. The earlier decision text implied rollback; that was wrong.
- **Corrected decision:** keep Fedora's default Btrfs layout with subvolumes for installed systems. Recovery method to test in a VM (Phase 6): before an upgrade, take a read-only snapshot of the root subvolume (`btrfs subvolume snapshot -r / /var/backups/pendo-pre-upgrade-<date>`) and back up `/home` with the existing backup helper. If the upgrade fails, boot Fedora rescue media, mount the Btrfs pool and boot the snapshot or restore the pre-upgrade subvolume; use the rescue entry/previous kernel for non-filesystem failures. Until that test exists, the only recovery is rescue boot + backup restore; document that plainly.

### 4d. Other decisions unchanged
- Traditional RPM + DNF5 system model (no bootc/Atomic), even though Fedora 45 also ships COSMIC Atomic.
- One Update Manager over signed `pendo-updates` repos; replace/rebase the Linux Mint fork.
- Exam Mode enforcement design after a written threat model.
- Branding packaged as RPMs.
- Licensing blocked pending owner decision.
- Fedora 45 + COSMIC only.

## 5. Technical and security risks
- Critical (WIP only): fake authorization, unsafe RPM install, fake Exam Mode, broken Classroom Hub. Contained on `wip/reviewed-2.1-scripts`.
- High: platform mismatch; unpinned upstream build inputs; empty `pendo-updates`; APT-only update manager fork; no VM boot test; UEFI/Secure Boot unverified.
- Medium: Plymouth mismatch; no os-release/branding packages; no license; shared-PC isolation missing; stale reports.
- Low: CI artifacts unsigned; 4:3 wallpaper; no COSMIC accessibility audit.
- Secrets: none found in git history or WIP files.

## 6. Prioritized roadmap
See `docs/ROADMAP.md`. Order: foundation (F45 COSMIC via kiwi, pinned inputs, VM boot test, `pendo-release`) → branding → core apps → school features → quality → release.
