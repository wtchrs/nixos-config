{
  config,
  inputs,
  root,
  ...
}:

let
  inherit (inputs.nixpkgs) lib;

  flakeConfig = config;
in
{
  perSystem =
    {
      system,
      pkgs,
      self',
      ...
    }:
    let
      hostChecks = lib.filterAttrs (_: check: check.system == system) (
        lib.mapAttrs' (
          name: host: lib.nameValuePair "nixos-${name}" host.config.system.build.toplevel
        ) flakeConfig.flake.nixosConfigurations
      );

      homeChecks = lib.filterAttrs (_: check: check.system == system) (
        lib.mapAttrs' (
          name: home: lib.nameValuePair "home-${name}" home.activationPackage
        ) flakeConfig.flake.homeConfigurations
      );

      statixCheck = pkgs.runCommand "statix-check" { nativeBuildInputs = [ pkgs.statix ]; } ''
        cd ${root}
        statix check .
        touch $out
      '';

      proton = flakeConfig.flake.lib.proton-runtime { inherit lib pkgs; };
      winRunPackage = pkgs.callPackage ../home/programs/win-run/package.nix {
        protonRuntime = proton.package.steamcompattool;
      };
      winRunCheck = winRunPackage.overrideAttrs {
        doCheck = true;
      };

      neovimChecks = import ../../packages/neovim/nix/checks.nix {
        inherit pkgs;
        inherit (self'.packages) neovim;
      };

    in
    {
      # treefmt-nix also provides the `formatter` output and `checks.treefmt`.
      treefmt = {
        projectRootFile = "flake.nix";

        programs = {
          nixfmt.enable = true;
          stylua.enable = true;
          gofmt.enable = true;
          shfmt = {
            enable = true;
            indent_size = 2;
          };
        };

        # shfmt would collapse the hand-aligned color table.
        settings.formatter.shfmt.excludes = [ "modules/home/shell/lsd/ls_colors.sh" ];
      };

      checks =
        hostChecks
        // homeChecks
        // neovimChecks
        // {
          statix = statixCheck;
          zsh-startup = self'.packages.zsh-startup;
        }
        // lib.optionalAttrs (system == "x86_64-linux") {
          win-run = winRunCheck;
        };
    };
}
