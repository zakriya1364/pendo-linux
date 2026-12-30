Name:           pendo-release
Version:        2.1
Release:        1%{?dist}
Summary:        Pendo Linux release files and OS identity
License:        LicenseRef-Pendo
BuildArch:      noarch
Source0:        %{name}-%{version}.tar.gz

Requires:       fedora-release-common = 45

Provides:       system-release
Provides:       system-release(45)
Provides:       fedora-release = 45
Provides:       fedora-release-cosmic = 45
Provides:       fedora-release-variant = 45
Provides:       fedora-release-identity = 45
# pendo-release replaces only the Fedora identity packages that own
# /usr/lib/os-release. It deliberately keeps fedora-release-common installed
# so presets, issue files, swidtag, macros and dnf defaults are preserved.
Conflicts:      fedora-release-identity
Conflicts:      fedora-release-identity-cosmic
Conflicts:      fedora-release-identity-basic
Conflicts:      fedora-release-identity-workstation
Obsoletes:      fedora-release-identity
Obsoletes:      fedora-release-identity-cosmic
Obsoletes:      fedora-release-identity-basic
Obsoletes:      fedora-release-identity-workstation

%description
Pendo Linux release files: /etc/os-release (ID=pendo, ID_LIKE=fedora,
Fedora VERSION_ID preserved) and related identity files.

%prep
%autosetup -n %{name}-%{version}

%build
# nothing to build

%install
mkdir -p %{buildroot}
cp -a root/. %{buildroot}

%files
/usr/lib/os-release

%changelog
* Tue Dec 30 2026 Pendo Linux Team <noreply@example.invalid> - 2.1-1
- Add Pendo Linux release identity (ID=pendo, ID_LIKE=fedora, VERSION_ID=45)
