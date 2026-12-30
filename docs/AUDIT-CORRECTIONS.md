# Audit Correction Gate — Finding-by-Finding Reconciliation

Date: 2026-12-30. Baseline commit before corrections: `6b7a13a` on `pendo-2.1-dev`.

## Finding 1: separate committed findings from uncommitted findings
**Accepted. First audit was wrong to mix them.**

Evidence:
- `git show pendo-2.1-dev:usr/bin/pendo-update-check` = 124-line prototype. It only parses `--channel`, calls GitHub Releases API with `curl -s`, picks a tag with Python, and shows `zenity` dialogs. It has no password field, no Polkit, no `dnf5`, and no install path. Command: `git show pendo-2.1-dev:usr/bin/pendo-update-check | wc -l` → `124`.
- The fake authorization (`zenity --password`), `polkit_authorize`, `dnf5 install`, and signature text match exist only in the **uncommitted working-tree** file (`git diff usr/bin/pendo-update-check`; working-tree file is 356 lines). `usr/bin/pendo-exam-mode` and `usr/bin/pendo-classroom-hub` were untracked.
- Preserved on `wip/reviewed-2.1-scripts` commit `0cc7929` after secret scan (grep for tokens/keys/passwords: no credential values; only the string `zenity --password`).
- `build/inspect/` and `usr/bin/__pycache__/` were not committed.

## Finding 2: verify the 3 bugs in the committed script
**Accepted. All three reproduced.**

Test method: local mock harness. `/tmp/pendo-test/bin/curl` cats `$MOCK_RELEASE_FILE`; `/tmp/pendo-test/bin/zenity` logs args. Ran `bash /tmp/committed-update-check.sh --channel <ch>` with the committed file from `pendo-2.1-dev`.

1. Stable picks oldest:
   - Input: `[{"tag_name":"v2.2",...},{"tag_name":"v2.1",...},{"tag_name":"v2.0",...}]` (GitHub newest-first).
   - Code: `for release in reversed(data): ... print(tag); break`.
   - Observed dialog: `Channel: stable / Latest: v2.0`. Expected `v2.2`.
2. Testing skips pre-releases:
   - Input: `[{"tag_name":"v2.3-testing","prerelease":true,...},{"tag_name":"v2.1","prerelease":false,...}]`.
   - Code skips any `prerelease` before checking the tag for `testing`.
   - Observed dialog: "No releases found for testing channel". Expected `v2.3-testing` (or an explicit decision not to use release flags).
3. API error object crashes:
   - Input: `{"message":"Not Found"}` (curl returns HTTP 404 body with exit 0 because `-s` has no `-f`).
   - Observed: `AttributeError: 'str' object has no attribute 'get'`, exit 1. Cause: `reversed(data)` iterates dict keys.

## Finding 3: revisit D2 with KIWI descriptions; report last ISO kickstart source
**Accepted. D2 rewritten.**

Evidence:
- Last ISO run: `49089217665` (`2026-12-13`, success), <https://github.com/zakriya1364/pendo-linux/actions/runs/49089217665>. Artifact `iso-build-log` lines 150–152:
  `Fetching fedora-kickstarts branch f43 from https://git.almalinux.org/srbala/fedora-kickstarts.git`
  `Using fedora-kickstarts f43 (commit d1bbfe1)`; full hash from `git ls-remote` = `d1bbfe1211ead018371627991c529b4910f1bbd1`.
- `pagure.io/fedora-kickstarts` heads stop at `f43` + `main`; mirror same. No f44/f45.
- `pagure.io/fedora-kiwi-descriptions` branches: `f42 f43 f44 main rawhide` (no `f45`). `main`/`rawhide` at `4aec82eba1e440cefd40bb1ea79ebcbe3bd3b71c`; includes `components/desktops/cosmic.xml` (`cosmic-desktop-environment`), `teams/cosmic.xml` (`COSMIC-Live`, `COSMIC-Disk`, `fedora-release-cosmic`), `config.sh` (`livesys_session="cosmic"`).
- Fedora 45 exists: `Fedora-COSMIC-Live-45-1.4.x86_64.iso` in `releases/45/Spins/x86_64/iso/`; metalinks `fedora-45` and `updates-released-f45` HTTP 200; `cosmic-session` F45 branch exists (mdapi `1.10.0-2.fc45`).
- Decision: use KIWI `COSMIC-Live` profile pinned to a commit for Fedora 45 COSMIC; stop the lorax/f43 fallback.

## Finding 4: fix D5 and upgrade guidance
**Accepted. D5 rewritten.**

Evidence:
- Fedora default filesystem is Btrfs: `/tmp/kiwi/components/boot.xml` `BootDiskCore` → `filesystem="btrfs" btrfs_root_is_subvolume="true"`, `fsmountoptions="x-systemd.growfs,compress=zstd:1"`, ext4 boot, 500 MB EFI, UEFI/GPT. Current repo deviates (`build-iso.sh` forces live root ext4; `pendo-install.ks` uses XFS on LVM).
- `dnf5 system-upgrade` has no rollback; it replaces packages in place.
- Corrected decision: use Fedora Btrfs layout with subvolumes. Recovery proposal to test in VM: read-only root subvolume snapshot before upgrade (`btrfs subvolume snapshot -r / /var/backups/pendo-pre-upgrade-<date>`) + `/home` backup; restore via Fedora rescue media. Until VM test exists, document rescue + backup restore only.

## Finding 5: COSMIC defaults use cosmic-config, not dconf
**Accepted. New D10 added; status updated.**

Evidence:
- `pop-os/libcosmic` `cosmic-config/src/lib.rs`: `Config::system(name, version)` uses `xdg::BaseDirectories::with_prefix("cosmic").find_data_file(<id>/v<version>)` (system data dirs, normally `/usr/share/cosmic/<id>/v<N>/`); `ConfigGet::get` falls back to the system default; values are RON.
- Fedora `cosmic-session.spec` requires `system-cosmic-config`.
- Decision: ship RON defaults under `/usr/share/cosmic/...`; existing GNOME dconf defaults are obsolete.

## Finding 6: SELinux status and non-root claim
**Accepted. Both corrected.**

Evidence:
- SELinux: only a build-time check exists (`pendo-payload.ks` `%post` fails if `/etc/selinux/config` lacks `SELINUX=enforcing`). No booted-VM check (`getenforce`, AVC audit) exists. Status changed from "tested" to "implemented but untested".
- Non-root claim is wrong: workflows use `container: fedora:44` without `user:`, so commands run as root; `build-iso.sh` explicitly checks `[ "$(id -u)" -eq 0 ]`; `preflight.yml` installs packages with `dnf -y install` without sudo. Removed the claim from AUDIT.md; noted in DECISIONS.md D11 and KNOWN-ISSUES.

## Corrections applied to files
- `docs/AUDIT.md` rewritten; `docs/AUDIT.txt` regenerated.
- `docs/DECISIONS.md`: D2, D3, D5, D7, D9, D10, D11 updated/added.
- `docs/STATUS.md`: SELinux status, WIP branch state, verified CI runs, COSMIC/Btrfs rows.
- `docs/KNOWN-ISSUES.md`: separated committed prototype bugs from WIP criticals; added recovery gap.
- `docs/ROADMAP.md`: Phase 2 uses KIWI Fedora 45 COSMIC; added snapshot recovery.
- No issue was closed only by documentation. Code fixes remain open work.
