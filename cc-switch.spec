%global debug_package %{nil}
%global _debugsource_packages 0
%global __strip /bin/true
%global __brp_check_rpaths %{nil}
%global _build_id_links none

%global upstream_tag v4.0.55
%global package_version 4.0.55

Name:           cc-switch
Version:        %{package_version}
Release:        1%{?dist}
Summary:        All-in-One Assistant for Claude Code, Codex & Gemini CLI

License:        MIT
URL:            https://github.com/farion1231/cc-switch
Source0:        https://github.com/farion1231/cc-switch/releases/download/v4.0.55/CC-Switch-v4.0.55-Linux-x86_64.rpm#/%{name}-%{version}-x86_64.rpm
Source1:        https://github.com/farion1231/cc-switch/releases/download/v4.0.55/CC-Switch-v4.0.55-Linux-arm64.rpm#/%{name}-%{version}-aarch64.rpm
Source2:        https://raw.githubusercontent.com/farion1231/cc-switch/%{upstream_tag}/LICENSE#/%{name}-%{version}-LICENSE

ExclusiveArch:  x86_64 aarch64

BuildRequires:  cpio
Requires:       gtk3
Requires:       hicolor-icon-theme
Requires:       libayatana-appindicator-gtk3
Requires:       openssl-libs
Requires:       webkit2gtk4.1

%description
CC Switch is an All-in-One Assistant for Claude Code, Codex & Gemini CLI,
repackaged into a signed Fedora COPR RPM from the official upstream Linux RPM
release.

%prep
rm -rf extracted
mkdir -p extracted
cp -p %{SOURCE2} ./LICENSE
%ifarch x86_64
(cd extracted && rpm2cpio %{SOURCE0} | cpio -idmu --quiet)
%endif
%ifarch aarch64
(cd extracted && rpm2cpio %{SOURCE1} | cpio -idmu --quiet)
%endif
test -x extracted/usr/bin/cc-switch
test -f extracted/usr/share/applications/cc-switch.desktop

%build
# Upstream ships prebuilt Tauri/Rust binaries inside the release RPM.

%install
install -Dpm0755 extracted/usr/bin/cc-switch %{buildroot}%{_bindir}/cc-switch
install -Dpm0644 extracted/usr/share/applications/cc-switch.desktop %{buildroot}%{_datadir}/applications/cc-switch.desktop

for icon in extracted/usr/share/icons/hicolor/*/apps/cc-switch.png; do
  rel="${icon#extracted/usr/share/}"
  install -Dpm0644 "$icon" "%{buildroot}%{_datadir}/${rel}"
done

%files
%license LICENSE
%{_bindir}/cc-switch
%{_datadir}/applications/cc-switch.desktop
%{_datadir}/icons/hicolor/*/apps/cc-switch.png

%changelog
* Tue Dec 15 2026 Automation <actions@github.com> - 4.0.55-1
- Repackage upstream v4.0.55
