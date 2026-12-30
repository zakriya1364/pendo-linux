# Pendo Linux — Decisions

Each decision records options, evidence, and reason. Revisit only with new evidence.

## D1. System model: traditional RPM + DNF5
- Options: traditional Fedora RPM system; image-based (bootc/Atomic).
- Decision: traditional RPM with DNF5.
- Reason: matches Fedora package management and school IT expectations. Fedora 45 also publishes `COSMIC-Atomic`, but image-based would change update and local-mirror design without a demonstrated need.

## D2. Image build tool: Fedora KIWI descriptions for Fedora 45 COSMIC
- Options: `livemedia-creator` with `fedora-kickstarts`; Fedora `fedora-kiwi-descriptions`; `pungi`.
- Evidence (2026-12-30):
  - `fedora-kickstarts` branches stop at `f43` (both `pagure.io/fedora-kickstarts` and `https://git.almalinux.org/srbala/fedora-kickstarts.git`). The last Pendo ISO used `f43` commit `d1bbfe1211ead018371627991c529b4910f1bbd1`.
  - `pagure.io/fedora-kiwi-descriptions` has branches `f42`, `f43`, `f44`, `main`, `rawhide` (no `f45` branch). `main`/`rawhide` at `4aec82eba1e440cefd40bb1ea79ebcbe3bd3b71c` (2026-05-07) define `COSMIC-Live` and `COSMIC-Disk` profiles (`cosmic-desktop-environment`, `fedora-release-cosmic`, `livesys_session="cosmic"`).
  - Fedora 45 COSMIC Spin ISO exists: `Fedora-COSMIC-Live-45-1.4.x86_64.iso`.
  - Fedora 45 `cosmic-session` package exists (mdapi: `1.10.0-2.fc45`); rawhide has `1.12.0`.
- Decision: replace the live ISO build with Fedora's KIWI descriptions (`COSMIC-Live` profile) pinned to a commit. Double-check which branch Fedora uses for F45 at build time; today only rawhide/main contains the COSMIC profiles. Pin by URL + commit hash in the repo. Stop using the f43 lorax fallback for Pendo 2.1.
- Reason: the lorax kickstart path cannot build Fedora 45 COSMIC. KIWI is Fedora's upstream tool for this image.

## D3. Fedora 45 and COSMIC only
- Decision: target Fedora 45 with COSMIC only. No GNOME default. Fedora 45 release exists (ISOs on dl.fedoraproject.org; metalinks `fedora-45` and `updates-released-f45` return HTTP 200).
- Reason: brief requirement; F44 support ends soon.

## D4. Release upgrades
- Decision: use Fedora's `system-upgrade` mechanism with Pendo packages carried across; test upgrade from the previous Pendo ISO in a VM.
- Reason: supported Fedora path, keeps repositories working, no reinstall.

## D5. Filesystem and recovery (corrected)
- Options: keep Fedora default Btrfs; ext4/XFS as currently modified in the repo; image rollback.
- Evidence:
  - Fedora's KIWI `components/boot.xml` (`BootDiskCore`) uses `filesystem="btrfs" btrfs_root_is_subvolume="true"`, `fsmountoptions="x-systemd.growfs,compress=zstd:1"`, ext4 `/boot`, 500 MB EFI partition, GPT/UEFI. Fedora's default is Btrfs with subvolumes.
  - Current repo deviates: `build/build-iso.sh` forces the live root partition to `ext4`; `pendo-install.ks` uses XFS on LVM.
  - `dnf5 system-upgrade` has **no rollback**: it replaces packages in place and does not snapshot or undo.
- Decision:
  - For installed systems, use Fedora's default Btrfs layout with subvolumes. Do not force ext4/XFS.
  - Recovery proposal to test in a VM (Phase 6): before an upgrade, create a read-only snapshot of the root subvolume (`btrfs subvolume snapshot -r / /var/backups/pendo-pre-upgrade-<date>`) and run the `/home` backup helper. On failure, boot Fedora rescue media, mount the Btrfs pool and boot/restore the snapshot (or boot the previous kernel for non-filesystem failures).
  - Until the VM test passes, document the actual recovery as rescue boot + backup restore only.
- Reason: no built-in rollback exists, so recovery needs a real, testable mechanism. Btrfs snapshots are native to Fedora's default layout.

## D6. Licensing
- Decision: **blocked pending owner decision.** No `LICENSE` file exists. Artwork and audio provenance unverified. Do not redistribute unverified audio.
- Reason: cannot ship a release with unclear rights.

## D7. Update infrastructure: one manager, signed repos
- Options: keep GitHub-Releases script; reuse Linux Mint `mintupdate`; thin DNF5/Polkit manager.
- Decision: `pendo-updates` hosts signed RPM repos (`pendo-stable`, `pendo-testing`) with `gpgcheck=1`; Update Manager is a thin GUI over `dnf5daemon-server` / DNF5 offline updates with Polkit authorization. The Linux Mint fork is APT/Debian and not usable. Replace/rebase decision after a Phase 4 spike. The committed prototype `pendo-update-check` has 3 verified bugs and is not a base to extend.
- Reason: brief forbids a second manager and requires signed metadata and testing→stable promotion. Signing key creation needs owner approval.

## D8. Exam Mode uses real enforcement
- Decision: dedicated exam account and restricted session with system policies (systemd/Polkit/SELinux/USBGuard/firewalld/NetworkManager). Threat model written before code. Do not ship the WIP script.
- Reason: "never disable a security mechanism"; current script is a false control.

## D9. Branding as packages; pinned build inputs
- Decision: all branding lives in RPM packages built from this repo. Required upstream build descriptions are pinned by URL + commit (or vendored) so builds are reproducible.
- Reason: updates must not undo branding; unpinned fetching is a supply-chain risk.

## D10. Desktop defaults use COSMIC's own configuration system
- Options: GNOME dconf; COSMIC `cosmic-config` RON files; patched COSMIC fork.
- Evidence:
  - `pop-os/libcosmic` `cosmic-config/src/lib.rs`: system defaults are read with `xdg::BaseDirectories::with_prefix("cosmic").find_data_file(<id>/v<version>)` (normally `/usr/share/cosmic/<id>/v<N>/`); user values are in `$XDG_CONFIG_HOME/cosmic/...`; values are RON files per key; `ConfigGet::get` falls back to system defaults.
  - Fedora `cosmic-session.spec` requires `system-cosmic-config`.
- Decision: ship Pendo desktop defaults as cosmic-config RON files under `/usr/share/cosmic/...` (own package or via Fedora's `system-cosmic-config`). Do not use dconf for COSMIC settings. The existing GNOME dconf defaults are obsolete and will be replaced.
- Reason: supported COSMIC mechanism, no fork, survives package updates.

## D11. Secrets and CI
- Decision: never commit secrets; `GITHUB_TOKEN` only with minimal permissions; release signing keys only with owner approval.
- Note: CI runs in Fedora containers as root; `build-iso.sh` requires root inside the disposable container. The earlier "non-root build" claim was wrong.
