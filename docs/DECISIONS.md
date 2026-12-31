# Pendo Linux — Decisions

Each decision records options, evidence, and reason. Revisit only with new evidence.

## D1. System model: traditional RPM + DNF5
- Options: traditional Fedora RPM system; image-based (bootc/Atomic).
- Decision: traditional RPM with DNF5.
- Reason: matches Fedora package management and school IT expectations. Fedora 45 also publishes `COSMIC-Atomic`, but image-based would change update and local-mirror design without a demonstrated need.

## D2. Image build tool: Fedora KIWI descriptions for Fedora 45 COSMIC
- Options: `livemedia-creator` with `fedora-kickstarts`; Fedora `fedora-kiwi-descriptions`; `pungi`.
- Evidence (2026-12-30, Forge reachable):
  - Source of truth `https://forge.fedoraproject.org/releng/kiwi-descriptions.git` has branch `f45` at commit `daf359394913068f4fc18a8b7aafc404caeb8257` (2026-09-18). It defines `COSMIC-Live` (`iso`) and `COSMIC-Disk` (`oem`) profiles using `cosmic-desktop-environment`, `fedora-release-cosmic`, `livesys_session="cosmic"`, `Fedora.kiwi` release 45, packagemanager `dnf5`.
  - pagure.io is retired. Its copy has no `f45` branch and is treated as stale, not used.
  - `fedora-kickstarts` stops at `f43` (AlmaLinux mirror). The last Pendo ISO used `f43` commit `d1bbfe1211ead018371627991c529b4910f1bbd1`. `build/build-iso.sh` now requires the exact `f$PENDO_FEDORA` branch and fails otherwise (tested: Fedora 45 fails, Fedora 43 returns `f43`).
  - Fedora 45 COSMIC Spin ISO exists: `Fedora-COSMIC-Live-45-1.4.x86_64.iso`; `cosmic-session` F45 branch exists.
- Decision: build the ISO from Fedora's KIWI descriptions, branch `f45` pinned to commit `daf359394913068f4fc18a8b7aafc404caeb8257`, profile `COSMIC-Live`, via `build/build-iso-kiwi.sh`. Refuse to build if the clone HEAD does not match the pin.
- Reason: lorax/f43 cannot build Fedora 45 COSMIC; KIWI is Fedora's upstream tool for this image.
- Note (2026-12-30, owner): no VM/QEMU boot tests in CI. Boot and install verification is manual on physical hardware at the end.

## D3. Fedora 45 and COSMIC only
- Decision: target Fedora 45 with COSMIC only. No GNOME default. Fedora 45 release exists (ISOs on dl.fedoraproject.org; metalinks `fedora-45` and `updates-released-f45` return HTTP 200).
- Reason: brief requirement; F44 support ends soon.

## D4. Release upgrades
- Decision: use Fedora's `system-upgrade` mechanism with Pendo packages carried across; test upgrade from the previous Pendo ISO in a VM.
- Reason: supported Fedora path, keeps repositories working, no reinstall.

## D5. Filesystem and recovery (corrected)
- Status: **not started** for the recovery test. Must stay not started until a failed upgrade has actually been recovered in a VM.
- Options: keep Fedora default Btrfs; ext4/XFS as currently modified in the repo; image rollback.
- Evidence:
  - Fedora's KIWI `components/boot.xml` (`BootDiskCore`) uses `filesystem="btrfs" btrfs_root_is_subvolume="true"`, `fsmountoptions="x-systemd.growfs,compress=zstd:1"`, separate ext4 `/boot`, 500 MB EFI partition, GPT/UEFI. Fedora's default is Btrfs with subvolumes.
  - Current repo deviates: `build/build-iso.sh` forces live root ext4; `pendo-install.ks` uses XFS on LVM.
  - `dnf5 system-upgrade` has **no rollback**: it replaces packages in place and does not snapshot or undo.
- Decision:
  - For installed systems, use Fedora's default Btrfs layout with subvolumes. Do not force ext4/XFS.
  - Recovery proposal (to test in a VM, Phase 6):
    1. **Before upgrade, back up all boot-critical parts**, not just root:
       - read-only snapshot of the root Btrfs subvolume: `btrfs subvolume snapshot -r / /var/backups/pendo-pre-upgrade-<date>/root`;
       - copy of `/boot` (kernel, initramfs, GRUB config) to the backup location, since `/boot` is a separate ext4 partition and is not inside the root snapshot;
       - copy of the EFI system partition contents (`/boot/efi/EFI`, including shim/GRUB) to the backup location;
       - `/home` backup with the existing backup helper.
    2. **To recover a failed upgrade:** boot Fedora rescue media, mount the Btrfs pool read-only first, then create a **writable copy** of the read-only snapshot (for example `btrfs subvolume snapshot <ro-snapshot> <new-root>` or `btrfs property set -ts <copy> ro false` on a copied snapshot — never write to the read-only snapshot), swap the broken root subvolume with the writable copy, restore `/boot` and `/boot/efi/EFI` from the backup, then re-check GRUB/initramfs.
    3. For non-filesystem failures, boot the previous kernel or rescue entry first.
  - Until the VM test recovers a deliberately failed upgrade, document the only working recovery as rescue boot + backup restore. The tested snapshot restore is "not started".
- Reason: no built-in rollback exists; `/boot` and the EFI partition are outside the root snapshot and must be covered explicitly.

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

## D12. Pendo release identity package (pendo-release)
- Status: implemented but untested (RPM built and installed in KIWI COSMIC ISO in CI run `52904146291`; runtime identity verification pending).
- Package: `packages/pendo-release` (spec + root tree). Ships `/usr/lib/os-release` (ID=pendo, ID_LIKE=fedora, VERSION_ID="45") plus `/etc/os-release`, `/etc/fedora-release`, `/etc/redhat-release`, `/etc/system-release`.
- Evidence (static, 2026-12-30):
  - Tarball layout matches `%autosetup -n %{name}-%{version}` (`pendo-release-2.1/` with `root/`).
  - `/etc/os-release` symlink target `../usr/lib/os-release` resolves to `/usr/lib/os-release`.
  - `/etc/redhat-release` and `/etc/system-release` symlink to `fedora-release`.
  - `VERSION_ID="45"` is quoted in `/usr/lib/os-release`; Fedora's own value is unquoted `45`. Both are valid os-release syntax.
- Fedora file owners found (Fedora 45 `fedora-release` spec, branch f45):
  - `fedora-release-common` owns `/etc/os-release`, `/etc/fedora-release`, `/etc/redhat-release`, `/etc/system-release`, `/etc/system-release-cpe`, `/usr/lib/fedora-release`, `/usr/lib/system-release-cpe`.
  - `fedora-release-identity-*` (including `identity-cosmic`) owns `/usr/lib/os-release` via `RemovePathPostfixes`.
  - Fedora variant bases (e.g. `fedora-release-cosmic`) provide `fedora-release`, `fedora-release-variant`, `system-release`, `system-release(%{version})` and require `fedora-release-common`.
- Correction made: original spec had self-conflicts (`Conflicts: fedora-release` while `Provides: fedora-release = 45`; same for `fedora-release-cosmic`). Those Conflicts lines were removed. Added `Provides: system-release(45)`, `fedora-release-variant = 45`, `fedora-release-identity = 45`.
- Further correction: pendo-release must not obsolete or conflict with `fedora-release-common`, because that package owns presets, issue files, swidtag, macros, CPE and dnf defaults. pendo-release now requires `fedora-release-common = 45` and only replaces the `fedora-release-identity*` packages that own `/usr/lib/os-release`. It no longer ships `/etc/os-release` or other common-owned files; the common package's `/etc/os-release` symlink points at pendo's `/usr/lib/os-release`.
- `system-release(releasever)` is NOT provided by pendo-release. Upstream Fedora only provides `system-release(releasever)` on Rawhide; stable Fedora 45 does not. Pendo follows upstream and relies on `VERSION_ID="45"` for DNF `$releasever`.
- Owner decisions still needed:
  - License tag stays `LicenseRef-Pendo` (no license chosen).
  - Changelog identity stays the placeholder `Pendo Linux Team <noreply@example.invalid>` (no maintainer identity chosen).
  - Whether `/etc/fedora-release` (which still reports Fedora via common's `/usr/lib/fedora-release`) should also be branded, and if so how without replacing common.
- Integration: `pendo-release` is now listed in `installer/kickstart/pendo-payload.ks`. It is not yet in the KIWI COSMIC path (`build/build-iso-kiwi.sh`); that needs a repo injection/package replacement step.
