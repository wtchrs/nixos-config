# NixOS Configuration

Personal Nix flake for NixOS hosts and standalone Home Manager profiles.

## Outputs

- `nixosConfigurations`: `notebook`, `vm`, `srv-cloud-2`
- `homeConfigurations`: `archlinux@notebook`, `ubuntu@srv-cloud-1`
- `nixosModules`: reusable NixOS modules exported from `modules/nixos`
- `homeModules`: reusable Home Manager modules exported from `modules/home`
- `overlays`: package overlays used by this flake
- `packages.<system>.neovim`: the configured Neovim; run it with `nix run github:wtchrs/nixos-config#neovim`
- `packages.<system>.zsh-startup`: measures interactive zsh startup and compares saved reports; run `nix run .#zsh-startup -- --help`
- `packages.<system>.tms`: the tmux session selector bound to `prefix s`
- `packages.x86_64-linux.win-run`: the Windows program launcher used by `homeModules.programs-win-run`

## Layout

- `flake.nix`: delegates flake assembly to `nixos-unified`.
- `modules/flake-parts/`: defines flake outputs, checks, the treefmt formatter, dev shells, modules, packages, and overlays.
- `configurations/nixos/<host>/default.nix`: entry point for each NixOS host.
- `configurations/home/<profile>/default.nix`: entry point for each standalone Home Manager profile.
- `modules/nixos/`: shared NixOS modules.
- `modules/home/`: shared Home Manager modules.
- `overlays/`: local package overlays.
- `packages/neovim/`: Neovim configuration and package. See [its README](packages/neovim/README.md).
- `lib/colors.nix`: the hand-written colors exported as `lib.colors`. Configurations reference its role names. Built-in app themes are selected by name in their own modules.
- `lib/zenwritten.nix`: the Zenwritten palettes exported as `lib.zenwritten`. `darkLifted` raises the dark palette to a brighter luminance level with the same contrast ratios. Zed uses `darkLifted`. VSCode applies the same lift to its theme file with `liftedChannels`.
- `lib/proton-runtime.nix`: shared Proton runtime helper exported as `lib.proton-runtime`.

## Shared Modules

Configurations select exported feature modules explicitly:

- `nixosModules.default` imports the base system, cache, and Home Manager integration. `nixosModules.cli` includes the configured Neovim. `remote-access` enables SSH and Tailscale, and `docker` enables Docker.
- `homeModules.core` imports the shared shell and CLI configuration. `homeModules.editors` installs Neovim and Vim, `development` installs Node.js and pnpm, and `documents` provides typesetting and document processing tools.
- `homeModules.development-database-tools` configures pgcli and mycli and is explicitly imported by both notebook profiles.

## Usage

Apply a NixOS host:

```bash
sudo nixos-rebuild switch --flake .#notebook
```

Apply a standalone Home Manager profile:

```bash
home-manager switch --flake .#archlinux@notebook
```

Run checks:

```bash
nix flake check
```

Format files:

```bash
nix fmt
```

`nix fmt` runs treefmt with nixfmt, stylua, gofmt, and shfmt.
The formatter configuration is in `modules/flake-parts/checks.nix`.
`nix flake check` also runs `checks.<system>.treefmt`, which fails when a file is not formatted.

## Windows Programs

Both notebook Home Manager profiles import the independent `homeModules.programs-win-run` module. Default EXE/MSI associations are user settings; the module does not manage `mimeapps.list`. The Go launcher supports `open`, `launch`, and a manually started `watch`; no watcher service or prefix migration is installed. Existing prefixes are left untouched by activation.

See [win-run setup, commands, environment, and checks](modules/home/programs/win-run/README.md). The shared runtime is exported as `lib.proton-runtime` for both Steam and win-run.

## Adding Configurations

Add NixOS hosts under `configurations/nixos/<host>/default.nix` and register them in `modules/flake-parts/configurations.nix`.

Add standalone Home Manager profiles under `configurations/home/<profile>/default.nix` and register them in `modules/flake-parts/configurations.nix`.

Configuration entries should import shared modules through `self.nixosModules.*` and `self.homeModules.*`.

## srv-cloud-2 Installation

`srv-cloud-2` uses `disko`; installing with `nixos-anywhere` repartitions the disks declared in `configurations/nixos/srv-cloud-2/disko.nix`. This is destructive.

```bash
nix run github:nix-community/nixos-anywhere -- \
  --flake .#srv-cloud-2 \
  --target-host <user>@<server-ip> \
  -i <private-key-path> \
  --build-on local \
  --copy-host-keys \
  --generate-hardware-config nixos-generate-config ./configurations/nixos/srv-cloud-2/hardware-configuration.nix \
  --print-build-logs
```

Deploy later changes from another machine. The server is `aarch64-linux`, so it builds the configuration itself; sudo asks for the `nixos` password.

```bash
nixos-rebuild switch --flake .#srv-cloud-2 \
  --build-host nixos@<server-ip> \
  --target-host nixos@<server-ip> \
  --sudo --ask-sudo-password
```
