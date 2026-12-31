Name:           pendo-defaults
Version:        2.1
Release:        1%{?dist}
Summary:        Pendo Linux branding, GNOME defaults and helper services
License:        LicenseRef-Pendo
BuildArch:      noarch
Source0:        %{name}-%{version}.tar.gz

Requires:       dconf
Requires:       gnome-shell-extension-dash-to-dock
Requires:       rsync
Requires:       flatpak
Requires:       plymouth
BuildRequires:  systemd-rpm-macros
BuildRequires:  ImageMagick
BuildRequires:  librsvg2-tools

%description
Wallpaper, logo, system-wide dconf defaults (Dash to Dock, wallpaper, media
handling, idle/lock), gnome-initial-setup vendor config, systemd units for
optional backup/scan/Flatpak setup, and small administration helpers.

%prep
%autosetup -n %{name}-%{version}
mkdir -p build
if command -v rsvg-convert >/dev/null 2>&1; then
    rsvg-convert -w 256 -h 256 -o build/pendo-logo.png assets/pendo-logo.svg
elif command -v convert >/dev/null 2>&1; then
    convert -background none assets/pendo-logo.svg -resize 256x256 build/pendo-logo.png
elif command -v magick >/dev/null 2>&1; then
    magick -background none assets/pendo-logo.svg -resize 256x256 build/pendo-logo.png
else
    echo "No SVG to PNG converter (install ImageMagick or librsvg2-tools)" >&2
    exit 1
fi

%build
# nothing to build

%install
mkdir -p %{buildroot}
cp -a root/. %{buildroot}
mkdir -p %{buildroot}/etc/skel/Portfolio/Code \
         %{buildroot}/etc/skel/Portfolio/Media \
         %{buildroot}/etc/skel/Portfolio/Documents
mkdir -p %{buildroot}/etc/pendo
install -D -m 0644 assets/pendo-wallpaper.webp \
    %{buildroot}/usr/share/backgrounds/pendo/pendo-default.webp
install -D -m 0644 assets/pendo-logo.svg \
    %{buildroot}/usr/share/icons/hicolor/scalable/apps/pendo-logo.svg
install -D -m 0644 build/pendo-logo.png \
    %{buildroot}/usr/share/plymouth/themes/pendo/logo.png

%post
# Select the Pendo Plymouth theme without owning /etc/plymouth/plymouthd.conf
# (that file is owned by the plymouth package).
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme pendo >/dev/null 2>&1 || :
fi

%posttrans
dconf update || :

%files
%config(noreplace) /etc/dconf/db/local.d/01-pendo-desktop
%config(noreplace) /etc/dconf/db/local.d/locks/01-pendo-locks
%config(noreplace) /etc/ssh/sshd_config.d/10-pendo.conf
%config(noreplace) /etc/gitconfig
%config(noreplace) /etc/xdg/fastfetch/config.jsonc
/etc/profile.d/pendo-dev.sh
/etc/skel/Portfolio
%dir /etc/pendo
/usr/share/backgrounds/pendo
/usr/share/gnome-background-properties/pendo-wallpapers.xml
/usr/share/icons/hicolor/scalable/apps/pendo-logo.svg
/usr/share/pendo
/usr/share/plymouth/themes/pendo
/usr/libexec/pendo
/usr/bin/pendo-lab-reset
%{_unitdir}/pendo-*.service
%{_unitdir}/pendo-*.timer

%changelog
* Sun Nov 22 2026 Pendo Linux Team <noreply@example.invalid> - 2.1-1
- Updated to Pendo Linux 2.1
- Added Plymouth logo PNG conversion and inclusion
- Updated Fastfetch configuration
- Refined DNF5 integration
