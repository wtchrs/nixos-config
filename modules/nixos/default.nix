{
  config,
  flake,
  lib,
  ...
}:

let
  inherit (flake) inputs self;
  overlays = builtins.attrValues self.overlays;
in

{
  imports = [
    inputs.home-manager.nixosModules.home-manager

    ./core/base.nix
    ./core/cache.nix
  ];

  nixpkgs = {
    config.allowUnfree = true;
    inherit overlays;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit flake inputs;
    };
  };

  # Activation runs dconf on a private bus from a login shell, whose GIO_EXTRA_MODULES
  # loads gvfs. The bus closes while gvfsd-fuse starts, so it crashes and leaves a dead
  # FUSE mount at ~/.gvfs. Local GIO file access keeps gvfs out of activation.
  systemd.services = lib.mapAttrs' (
    user: _: lib.nameValuePair "home-manager-${user}" { environment.GIO_USE_VFS = "local"; }
  ) config.home-manager.users;
}
