{ lib, ... }:

{
  services = {
    tlp = {
      enable = true;
      pd.enable = true;

      # The NVIDIA GPU needs both its PCI bridge and HDMI audio function
      # to suspend before it can reach D3cold on AC power.
      settings.RUNTIME_PM_ENABLE = [
        "00:01.0"
        "01:00.1"
      ];
    };
    power-profiles-daemon.enable = false;
  };

  systemd = {
    # Keep systemd's rfkill state store/restore enabled despite the TLP module masking it
    services.systemd-rfkill.enable = lib.mkForce true;
    sockets.systemd-rfkill.enable = lib.mkForce true;
  };
}
