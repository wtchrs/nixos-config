# NixOS Configuration

Personal Nix flake for NixOS hosts and standalone Home Manager profiles.

## Configurations

| Configuration | Platform | Type |
| --- | --- | --- |
| [`notebook`](configurations/nixos/notebook/default.nix) | x86_64-linux | NixOS |
| [`vm`](configurations/nixos/vm/default.nix) | x86_64-linux | NixOS |
| [`srv-cloud-2`](configurations/nixos/srv-cloud-2/README.md) | aarch64-linux | NixOS |
| [`archlinux@notebook`](configurations/home/archlinux@notebook/default.nix) | x86_64-linux | Home Manager |
| [`ubuntu@srv-cloud-1`](configurations/home/ubuntu@srv-cloud-1/default.nix) | aarch64-linux | Home Manager |

## Usage

Run local commands from the repository root.
Use `path:.` to include untracked files.

Apply the NixOS notebook configuration.

```bash
sudo nixos-rebuild switch --flake path:.#notebook
```

On Arch Linux, apply the standalone Home Manager profile.

```bash
home-manager switch --flake 'path:.#archlinux@notebook'
```

For remote deployment, installation, and recovery, see the [srv-cloud-2 guide](configurations/nixos/srv-cloud-2/README.md).

Run a package independently of a profile.

```bash
nix run path:.#neovim
nix run path:.#zsh-startup -- --help
nix run path:.#tms
```

See the [Neovim guide](packages/neovim/README.md) for use outside this checkout.
`zsh-startup` measures interactive Zsh startup and compares saved reports.
`tms` opens the tmux session selector bound to `prefix s`.

## Development

```bash
# Evaluate both architectures without building.
nix flake check path:. --all-systems --no-build --no-write-lock-file

# Build checks for the local platform, including host and home configurations.
nix flake check path:.

# Format Nix, Lua, Go, and shell files.
nix run "path:.#formatter.$(uname -m)-linux"
```

To add a profile, create `configurations/nixos/<host>/default.nix` or `configurations/home/<profile>/default.nix`.
Import shared modules through `self.nixosModules` and `self.homeModules`.
Register the profile in [configurations.nix](modules/flake-parts/configurations.nix).

## Layout

- [flake.nix](flake.nix) pins the inputs through [flake.lock](flake.lock) and assembles the flake with flake-parts.
- [modules/flake-parts/](modules/flake-parts/) defines outputs, checks, the formatter, and development shells.
- [configurations/](configurations/) selects modules for each host and standalone profile.
- [modules/nixos/](modules/nixos/) and [modules/home/](modules/home/) contain shared system and user settings.
- [packages/](packages/) contains Neovim and `zsh-startup`. The [tms source](modules/home/shell/tmux/session/) lives with tmux.
- [overlays/](overlays/) contains local package overrides.
- [lib/](lib/) provides color palettes and the Proton runtime helper.
