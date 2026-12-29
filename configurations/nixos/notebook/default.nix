{
  flake,
  lib,
  pkgs,
  ...
}:

let
  inherit (flake) inputs self;
  username = "nixos";
  hostName = "notebook-nixos";
in
{
  imports = [
    self.nixosModules.default
    self.nixosModules.cli
    self.nixosModules.remote-access
    self.nixosModules.docker
    ({ pkgs, ... }: {
      users.users.${username} = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "docker"
          "networkmanager"
          "render"
        ];
        shell = pkgs.zsh;
      };
    })

    self.nixosModules.graphics-desktop
    self.nixosModules.graphics-gaming

    inputs.grub2-themes.nixosModules.default
    self.nixosModules.graphics-grub-theme

    ./hardware-configuration.nix
    ./cache.nix
    ./gpu.nix
    ./nix-ld.nix
    ./neru.nix
    ./power.nix
  ];

  _module.args = {
    inherit username;
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = hostName;

  # Use grub
  boot.loader = {
    systemd-boot.enable = false;

    grub = {
      enable = true;
      configurationLimit = 5;
      device = "nodev";
      useOSProber = true;
      efiSupport = true;
    };

    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  # Use latest linux kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking = {
    networkmanager.enable = true;
    firewall.allowedTCPPorts = [ ];
    firewall.allowedUDPPorts = [ ];
  };

  # The pending wait-online job holds back the Type=idle greeter for up to 5 seconds.
  # Units that want network-online.target (tailscaled, docker) follow network changes later.
  systemd.services.NetworkManager-wait-online.enable = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  zramSwap = {
    enable = true;
    memoryPercent = 100;
    algorithm = "zstd";
    priority = 100;
  };

  services = {
    # Do not accept SSH logins. remote-access still provides Tailscale.
    openssh.enable = lib.mkForce false;

    # Override the empty operator from remote-access for desktop controls.
    tailscale.extraSetFlags = lib.mkForce [ "--operator=${username}" ];

    # live tree of systemd jobs on the boot/poweroff console.
    bootvine.enable = true;
    blueman.enable = true;
    btrfs.autoScrub = {
      enable = true;
      # The NVMe uses the "none" I/O scheduler, so the unit's idle I/O class has no effect.
      limit = "300M";
    };
    fwupd.enable = true;
    earlyoom = {
      enable = true;
      enableNotifications = true;
    };
  };

  # Do not change after installation.
  system.stateVersion = "26.05";

  home-manager.users.${username}.imports = [
    self.homeModules.core
    self.homeModules.editors
    self.homeModules.development
    self.homeModules.documents
    self.homeModules.nixos
    self.homeModules.graphics-desktop
    self.homeModules.graphics-desktop-nvidia
    self.homeModules.graphics-develop-vscode
    self.homeModules.graphics-develop-zed
    self.homeModules.programs-rex
    self.homeModules.development-database-tools
    self.homeModules.identity-git-gpg
    (_: { home.stateVersion = "26.05"; })
  ];
}
