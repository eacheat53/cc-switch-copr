# CC Switch COPR Repository

Automated RPM packaging for [farion1231/cc-switch](https://github.com/farion1231/cc-switch), synced daily via GitHub Actions and built on Fedora COPR.

[![Copr build status](https://copr.fedorainfracloud.org/coprs/frugally7417/cc-switch/package/cc-switch/status_image/last_build.png)](https://copr.fedorainfracloud.org/coprs/frugally7417/cc-switch/)

## Enable COPR

```sh
sudo dnf copr enable frugally7417/cc-switch
```

## Install

```sh
sudo dnf install cc-switch
```

## Architecture Support

- `x86_64`
- `aarch64`

## GitHub Actions Setup

1. Create the COPR project `frugally7417/cc-switch` with the desired Fedora chroots (e.g. `fedora-44-x86_64`, `fedora-43-x86_64`).
2. Add repository secret `COPR_CONFIG` with the contents of `~/.config/copr`.
3. Push to `main` or manually trigger the **Update Spec & Build COPR** workflow.
