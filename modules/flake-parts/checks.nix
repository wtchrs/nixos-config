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

      neovimChecks = import ../../packages/neovim/nix/checks.nix {
        inherit pkgs;
        inherit (self'.packages) neovim;
      };

    in
    {
      # treefmt-nix also provides the `formatter` output and `checks.treefmt`.
      treefmt = {
        projectRootFile = "flake.nix";

        # A `path:` flake source includes .git. The check then runs `git commit` in
        # the copied repository, which has nothing to commit and fails.
        projectRoot = lib.cleanSource root;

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
          tms = self'.packages.tms;
        }
        // lib.optionalAttrs (system == "x86_64-linux") {
          win-run = self'.packages.win-run;
        };
    };
}
