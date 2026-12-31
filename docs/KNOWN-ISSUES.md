# Pendo Linux 2.1 — Known Issues

Last updated: 2026-12-31.

## High
1. No VM boot, install or runtime test in CI. No built ISO is proven to boot. CI run 52913026355 produced pendo-linux-2.1-x86_64.iso (SHA-256 98fdb1ec...) but boot verification is manual only.
2. Plymouth theme selection via %post (plymouth-set-default-theme pendo) is not confirmed executed in CI logs. The scriptlet exists in pendo-defaults.spec and the binary plymouth-set-default-theme is present in the image-root, but dnf5 does not log %post output in the iso-build.log.
3. pendo-defaults files in the image root are not confirmed via logs. The RPM inspection step (rpm -qilp etc.) output is not captured in the rpm-build.log artifact; only build output is logged. The iso-build.log shows the rpm -qa --qf command being executed on the image but its output is not captured.
4. The Fedora.x86_64-45.packages file (actual package list from the image) is created during KIWI build but not uploaded as a separate CI artifact.

## Medium
5. pendo-package-groups.xml exists but is not used by the KIWI build. KIWI uses @cosmic-desktop-environment and other groups, not comps XML from pendo-package-groups.xml. pendo-base resolution is not verified.
6. COSMIC desktop defaults (cosmic-config RON format) not yet investigated or implemented.
7. /etc/os-release branding and pendo-release package exist (implemented but untested); GRUB theme and installer branding still absent.
8. Plymouth script rewritten in Plymouth script language (Milestone 1); theme selection done via %post instead of owning /etc/plymouth/plymouthd.conf (owned by plymouth package). Not yet build- or boot-verified; visual success unproven.
9. No LICENSE file in any repo; artwork and audio provenance unverified.
10. Reports (2.1-README.md, preparation report) claim features absent from the tree.
11. Stray duplicate workflow .pendingo/.github/workflows/pendo-2.1-iso-build.yml outside git; invalid API usage. pagure.io is retired; its kiwi-descriptions copy is stale and not used.
12. Two in-tree workflows disagree on branch refs/triggers and both target Fedora 44.
13. Shared-computer privacy and session isolation not implemented.
14. Generated/vendored files (usr/bin/__pycache__/, build/inspect/) remain untracked in the working tree.
15. system-upgrade has no rollback; recovery method proposed but not tested.

## Medium (continued)
16. pendo-release RPM built and integrated in CI run 52913026355 (metadata, file list, provides/requires/conflicts/obsoletes verified; installed alongside fedora-release-common in the KIWI ISO). Local build still not possible (no rpmbuild/dnf/container runtime). Runtime identity verification pending.
17. pendo-defaults RPM built and integrated in CI run 52913026355 (files listed in %install: wallpaper, logo.svg, plymouth/logo.png, etc.; installed at [697/785] in bootstrap). Local build still not possible. Runtime file verification pending.
18. Plymouth packages installed (plymouth, plymouth-core-libs, plymouth-scripts) and dracut includes plymouth module; pendo theme files built by pendo-defaults but presence in image not confirmed via logs.
19. ISO produced in CI run 52913026355: pendo-linux-2.1-x86_64.iso, 3.3 GB, SHA-256 98fdb1ec0fa13bf5ef67815e1f850b8a9e81e4262ca2eec0ec7a0ee7bbf213f4. Full ISO not downloaded; boot test manual.

## Low
20. CI containers run as root; artifacts are not GPG signed or provenance-checked.
21. Wallpaper is 960x720 (4:3).
22. No COSMIC accessibility audit.
23. pendo-defaults %post scriptlet execution not confirmed in logs; requires boot verification or ISO inspection.
24. fastfetch config correctness not verified.

## Preserved WIP (do not merge into main or pendo-2.1-dev)
- Branch `wip/reviewed-2.1-scripts` at `0cc7929` holds the reviewed uncommitted scripts after a clean secret scan. Excludes generated files and vendored kickstarts.
