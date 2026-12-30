# Pendo Linux — Decisions

Each decision records options and reason. Revisit only with new evidence.

## D1. System model: traditional RPM + DNF5
- Options: traditional Fedora RPM system; image-based (bootc/Atomic).
- Decision: traditional RPM with DNF5.
- Reason: matches Fedora package management and school IT expectations; image-based would change update and local-mirror design without a demonstrated need. Revisit if immutable school labs become a requirement.

## D2. Image build tool: livemedia-creator now, compare kiwi for Fedora 45
- Options: `livemedia-creator` (lorax), `kiwi`, `pungi`.
- Decision: keep `livemedia-creator --no-virt` in a Fedora container until Fedora 45 is validated, then evaluate `kiwi` (Fedora moved image definitions toward kiwi) and switch only if it builds cleanly in GitHub Actions.
- Reason: current CI proves livemedia-creator works end to end; kiwi may become the supported path for F45 COSMIC Spin. Choose with a CI run, not assumptions.

## D3. Fedora 45 and COSMIC only
- Options: stay on Fedora 44 GNOME; move to Fedora 45 COSMIC.
- Decision: Fedora 45 with COSMIC only. GNOME is not added as a second default.
- Reason: brief requires it; Fedora 44 support ends soon; COSMIC is the target desktop. Current repo is F44+GNOME and counts as a gap, not a base.

## D4. Release upgrades
- Options: reinstall; `dnf5 system-upgrade` (Fedora's supported method); custom tool.
- Decision: use Fedora's `system-upgrade` mechanism with Pendo packages carried across; document the school procedure and test upgrade from the previous Pendo ISO.
- Reason: it is the supported Fedora path, keeps repositories working, and avoids a reinstall.

## D5. Rollback and recovery
- Options: btrfs snapshots by default; Fedora rescue + previous kernel; full image rollback.
- Decision: keep Fedora rescue boot entry, previous kernel, and `system-upgrade` rollback; evaluate optional btrfs snapshots later; keep Ext4/XFS defaults.
- Reason: works on old hardware and HDDs; no change to Fedora default filesystem. Snapshot tooling is added only if tested and maintainable.

## D6. Licensing
- Options: assume `LicenseRef-Pendo`; choose an explicit license.
- Decision: **blocked pending owner decision.** No `LICENSE` file exists. Artwork (wallpaper, logo) and audio provenance are unverified. Do not redistribute unverified audio (the earlier notes mark 5 files as not approved; they are absent from the tree).
- Reason: cannot ship a release with unclear rights.

## D7. Update infrastructure: one manager, signed repos
- Options: keep GitHub-Releases script; reuse Linux Mint `mintupdate`; build a thin DNF5/Polkit manager.
- Decision: `pendo-updates` hosts signed RPM repos (`pendo-stable`, `pendo-testing`) served with `gpgcheck=1`; the Update Manager is a thin GUI over `dnf5daemon-server` / DNF5 offline updates with Polkit authorization. The Linux Mint fork is not usable (APT/Debian). Replace it or rebase it — decision after a spike in Phase 4.
- Reason: brief forbids a second manager and requires signed metadata and testing→stable promotion of the same build. Signing key creation needs owner approval.

## D8. Exam Mode uses real enforcement
- Options: GUI/settings hiding; dedicated exam account + systemd/Polkit/SELinux/USBGuard/firewalld/NetworkManager restrictions.
- Decision: dedicated exam account and restricted session with system policies. Threat model written before code. Do not ship the current script.
- Reason: brief and rule "never disable a security mechanism". Current script is a false control.

## D9. Branding as packages, kickstart inputs pinned
- Options: mutate ISO post-build; ship packages; fetch upstream kickstarts at build time.
- Decision: all branding lives in RPM packages built from this repo. Required upstream kickstart content is pinned by URL and commit (or vendored) so builds are reproducible.
- Reason: updates must not undo branding; unpinned fetching is a supply-chain risk.

## D10. Secrets and CI
- Decision: never commit secrets; use `GITHUB_TOKEN` only with minimal permissions; release signing keys are added only with owner approval and stored in GitHub Environments/Secrets.
- Reason: keeps credentials out of logs and history.
