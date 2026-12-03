# Neovim configuration

This package provides a wrapped Neovim whose configuration is bundled into the Nix store.
The flake exposes it as `packages.<system>.neovim`.

## Getting started

Run the following commands:

```sh
nix run github:wtchrs/nixos-config#neovim

# or add this to your profile
nix profile add github:wtchrs/nixos-config#neovim
nvim
```

> [!NOTE]
> If `nix-command` and `flakes` features are not enabled, add `--experimental-features 'nix-command flakes'`.

This repository installs the package through `homeModules.editors` and `nixosModules.cli`.
To use it in another NixOS configuration, use the following setup:

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-config = {
      url = "github:wtchrs/nixos-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, ... }@inputs: {
    nixosConfigurations."hostname" = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [ ./configuration.nix ];
    };
  };
}
```

```nix
# configuration.nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = [
    inputs.nixos-config.packages.${pkgs.stdenv.hostPlatform.system}.neovim
  ];
}
```

## Development tools

Language servers, formatters, linters, debug adapters, and basic toolchains for
the enabled languages are bundled. Tools in the launching shell's `PATH` take
precedence. Internal utilities (`rg`, `fd`, `xxd`, and the Tree-sitter CLI) use
bundled versions first, including in Neovim terminals.

Use a project's development shell or direnv for its dependencies and tool
versions before launching Neovim. Inspect formatter and linter paths with
`:ConformInfo` and `:LintInfo`.

## Project-local configuration

The `exrc` option is enabled. Neovim runs a `.nvim.lua` file from the current
directory or a parent directory after you approve it with `:trust`. Neovim asks
again when the file changes. Use it for project-specific settings, such as LSP
server settings through `vim.lsp.config()`.

## Treesitter parsers

Treesitter parsers and queries are bundled by Nix and loaded from the Nix store.
Neovim does not download or compile parsers at startup. Update them by updating
the `nixpkgs` flake input and rebuilding the package, rather than running
`:TSUpdate` or `:TSInstall`.

## Checks

The `neovim-tools`, `neovim-java`, `neovim-lintinfo`, and `neovim-treesitter`
flake checks verify tool selection, Treesitter, LintInfo, Astro, and Java
integration. They are defined in `nix/checks.nix`. Run one check from the
repository root:

```sh
nix build path:.#checks.x86_64-linux.neovim-tools
```

## CodeDiff watcher

The wrapper disables watcher downloads with `CODEDIFF_WATCHER_NO_AUTO_INSTALL=1`.
Without a watcher, CodeDiff automatically refreshes by polling every 500 ms.

## Java: jdtls

Java uses LazyVim's `lang.java` extra with the bundled Eclipse JDT Language
Server (`jdtls`). Nix also provides Lombok and the Java debug and test bundles
that the extra would otherwise install with Mason.

- jdtls starts automatically for Java files in Maven, Gradle, or Git projects.
- The bundled jdtls always runs on its own Nix JDK (currently 25), regardless of
  the project's `JAVA_HOME`. A `jdtls` from the project's `PATH` takes
  precedence and selects Java from `JAVA_HOME` or `PATH` instead.
- The project's Java version comes from its build configuration. To analyze
  against a specific JDK, optionally register it in jdtls'
  `java.configuration.runtimes` setting.
- Debug with nvim-dap.

### Keybindings

| Key           | Mode           | Action                     |
| ------------- | -------------- | -------------------------- |
| `<leader>co`  | Normal         | Organize imports           |
| `<leader>cxv` | Normal, Visual | Extract variable           |
| `<leader>cxc` | Normal, Visual | Extract constant           |
| `<leader>cxm` | Visual         | Extract method             |
| `<leader>cgs` | Normal         | Go to super implementation |
| `<leader>cgS` | Normal         | Go to test subjects        |
| `<leader>tt`  | Normal         | Run all tests in the class |
| `<leader>tr`  | Normal         | Run the nearest test       |
| `<leader>tT`  | Normal         | Pick a test to run         |

## Dev shell

The repository's default development shell includes LSPs and formatters for Nix
and Lua. Start it from the repository root.

```sh
nix develop
# or with your favorite shell
nix develop -c zsh
```
