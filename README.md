# Floorp for Nix

A standalone Nix flake providing the Floorp browser for NixOS and other Linux distributions using Nix.

This project restores the `floorp-bin` package previously available in Nixpkgs and provides an independent way to install and maintain Floorp using official upstream binaries.

## Features

- Official Floorp release binaries
- Native Nix packaging with `wrapFirefox`
- NixOS integration through an overlay
- Support for x86_64-linux and aarch64-linux
- Automated upstream release tracking
- GitHub Actions build and update workflows
- Wayland and hardware acceleration support

## Quick start

Run Floorp without installing it:

```bash
nix run github:YOUR_USERNAME/floorp-nix
```

Install it into your Nix profile:

```bash
nix profile install github:YOUR_USERNAME/floorp-nix
```

## Installation on NixOS

### Flake-based configuration

Add the following input to your system flake:

```nix
inputs.floorp = {
  url = "github:YOUR_USERNAME/floorp-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Add the overlay to your NixOS configuration, with the `floorp` input available in the module scope:

```nix
{
  nixpkgs.overlays = [
    floorp.overlays.default
  ];

  environment.systemPackages = [
    pkgs.floorp-bin
  ];
}
```

### Traditional configuration.nix

Flake-based system configuration is not required.

Add the following to your `/etc/nixos/configuration.nix`, merging it with your existing configuration:

```nix
{ config, pkgs, ... }:

let
  floorp = builtins.getFlake
    "github:YOUR_USERNAME/floorp-nix";
in
{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.overlays = [
    floorp.overlays.default
  ];

  environment.systemPackages = [
    pkgs.floorp-bin
  ];
}
```

Rebuild your system:

```bash
sudo nixos-rebuild switch
```

For reproducible deployments, pin the repository to a specific Git revision.

## Building locally

```bash
git clone https://github.com/YOUR_USERNAME/floorp-nix.git
cd floorp-nix

nix build .#floorp-bin
./result/bin/floorp
```

To test the browser without modifying your existing profile:

```bash
nix run . -- --no-remote --profile "$(mktemp -d)"
```

## Available packages

| Package | Description |
|---|---|
| `default` | Wrapped Floorp browser |
| `floorp-bin` | Wrapped Floorp browser |
| `floorp-bin-unwrapped` | Unwrapped upstream binaries |

## Platform support

| Platform | Status |
|---|---|
| x86_64-linux | Locally tested |
| aarch64-linux | Packaged, pending validation |
| macOS | Not currently supported |

The package has been tested on NixOS 26.11 with the COSMIC desktop environment, native Wayland and AMD graphics.

## Updating

The update script retrieves the latest release metadata and SHA-256 digests from the official Floorp GitHub repository.

To update manually:

```bash
./update.sh
nix build .#floorp-bin
```

The repository also includes GitHub Actions workflows for automated update pull requests and build validation.

Browser updates are intended to be managed through Nix rather than the browser's built-in updater.

## Contributing

Issues and pull requests are welcome.

When reporting an issue, please include your NixOS or Nix version, system architecture, desktop environment and Floorp version.

## Credits

- [Floorp Project](https://github.com/Floorp-Projects/Floorp) — browser development and upstream releases.
- [Nixpkgs contributors](https://github.com/NixOS/nixpkgs) — original Floorp package and Firefox wrapping infrastructure.

The original package was removed from Nixpkgs in [PR #597655](https://github.com/NixOS/nixpkgs/pull/597655).

This project continues the packaging work independently.

## License

The Nix packaging and repository infrastructure are licensed under the MIT License.

Floorp and its bundled components retain their respective upstream licenses.

## Disclaimer

This is an unofficial community-maintained packaging project. It is not affiliated with or endorsed by the Floorp Project or the NixOS Foundation.
