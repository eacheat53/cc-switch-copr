#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_REPO="farion1231/cc-switch"
SPEC_FILE="cc-switch.spec"
FORCE=0

if [[ "${1:-}" == "--force" ]]; then
  FORCE=1
fi

GITHUB_API_HEADERS=(-H "Accept: application/vnd.github+json")
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  GITHUB_API_HEADERS+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

rel_json="$(curl -fsSL "${GITHUB_API_HEADERS[@]}" \
  "https://api.github.com/repos/${UPSTREAM_REPO}/releases/latest")"

tag="$(jq -r '.tag_name' <<<"$rel_json")"
if [[ -z "$tag" || "$tag" == "null" ]]; then
  echo "Failed to resolve latest release tag from ${UPSTREAM_REPO}" >&2
  exit 1
fi

if [[ "$FORCE" -eq 0 && -f "$SPEC_FILE" ]]; then
  current_tag="$(awk '/^%global upstream_tag / {print $3; exit}' "$SPEC_FILE")"
  if [[ "$current_tag" == "$tag" ]]; then
    echo "${SPEC_FILE} is already up to date (${tag}), skipping regeneration."
    exit 0
  fi
fi

x86_64_url="$(jq -er '
  [.assets[] | select(.name | test("^CC-Switch-.*-Linux-x86_64\\.rpm$"))]
  | .[0].browser_download_url
' <<<"$rel_json")"

aarch64_url="$(jq -er '
  [.assets[] | select(.name | test("^CC-Switch-.*-Linux-arm64\\.rpm$"))]
  | .[0].browser_download_url
' <<<"$rel_json")"

rpm_ver="${tag#v}"
rpm_ver="${rpm_ver//-/\~}"
changelog_date="$(LC_ALL=C date "+%a %b %d %Y")"

cat <<EOF > "$SPEC_FILE"
%global debug_package %{nil}
%global _debugsource_packages 0
%global __strip /bin/true
%global __brp_check_rpaths %{nil}
%global _build_id_links none

%global upstream_tag ${tag}
%global package_version ${rpm_ver}

Name:           cc-switch
Version:        %{package_version}
Release:        1%{?dist}
Summary:        All-in-One Assistant for Claude Code, Codex & Gemini CLI

License:        MIT
URL:            https://github.com/${UPSTREAM_REPO}
Source0:        ${x86_64_url}#/%{name}-%{version}-x86_64.rpm
Source1:        ${aarch64_url}#/%{name}-%{version}-aarch64.rpm
Source2:        https://raw.githubusercontent.com/${UPSTREAM_REPO}/%{upstream_tag}/LICENSE#/%{name}-%{version}-LICENSE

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
  rel="\${icon#extracted/usr/share/}"
  install -Dpm0644 "\$icon" "%{buildroot}%{_datadir}/\${rel}"
done

%files
%license LICENSE
%{_bindir}/cc-switch
%{_datadir}/applications/cc-switch.desktop
%{_datadir}/icons/hicolor/*/apps/cc-switch.png

%changelog
* ${changelog_date} Automation <actions@github.com> - ${rpm_ver}-1
- Repackage upstream ${tag}
EOF

echo "Generated ${SPEC_FILE} for upstream ${tag} (RPM version: ${rpm_ver})"
