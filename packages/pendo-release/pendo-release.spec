Name:           pendo-release
Version:        2.1
Release:        1%{?dist}
Summary:        Pendo Linux release files and OS identity
License:        LicenseRef-Pendo
BuildArch:      noarch
Source0:        %{name}-%{version}.tar.gz

Provides:       system-release
Provides:       fedora-release = 45
Provides:       fedora-release-cosmic = 45
Conflicts:      fedora-release
Conflicts:      fedora-release-cosmic
Conflicts:      fedora-release-workstation
Conflicts:      fedora-release-server
Conflicts:      fedora-release-cloud
Obsoletes:      fedora-release-cosmic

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
/etc/os-release
/etc/fedora-release
/etc/redhat-release
/etc/system-release

%changelog
* Tue Dec 30 2026 Pendo Linux Team <noreply@example.invalid> - 2.1-1
- Add Pendo Linux release identity (ID=pendo, ID_LIKE=fedora, VERSION_ID=45)
