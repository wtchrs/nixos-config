{ lib, ... }:

{
  services = {
    tailscale = {
      enable = lib.mkDefault true;
      extraSetFlags = [
        # Use sudo to access tailscale CLI
        "--operator="
      ];
    };

    openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
    };
  };
}
