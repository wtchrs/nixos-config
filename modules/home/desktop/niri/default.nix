{
  pkgs,
  ...
}:

let
  openGhosttyCwd = pkgs.writeShellApplication {
    name = "niri-open-ghostty-cwd";
    runtimeInputs = with pkgs; [
      coreutils
      jq
      procps
    ];
    text = builtins.readFile ./scripts/niri-open-ghostty-cwd.sh;
  };
in
{
  imports = [
    ./config/input.nix
    ./config/environments.nix
    ./config/autostarts.nix
    ./config/layout.nix
    ./config/animations.nix
    ./config/rules.nix
    ./config/effects.nix
    ./config/keybinds.nix
  ];

  home.packages = [
    pkgs.nirius
    openGhosttyCwd
  ];

  wayland.windowManager.niri = {
    enable = true;

    # The system provides the niri session units: NixOS through programs.niri,
    # other distributions through their niri package.
    systemd.enable = false;

    settings = {
      prefer-no-csd = { };
      screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
      cursor.xcursor-size = 20;

      debug.honor-xdg-activation-with-invalid-serial = { };
    };

    # Later configuration overrides earlier configuration, so the DMS files go last.
    # niri auto-configures monitors until DMS saves outputs.kdl.
    extraConfig = ''
      include optional=true "dms/alttab.kdl"
      include optional=true "dms/outputs.kdl"
    '';
  };
}
