{ pkgs, ... }:

{
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;

      extraPackages = with pkgs; [
        intel-media-driver
      ];
    };

    intel-gpu-tools.enable = true;

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = true;
      open = false;
      nvidiaSettings = true;

      prime = {
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
        offload.enable = true;
      };
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  security.wrappers.btop-cuda = {
    source = "${pkgs.btop-cuda}/bin/btop";
    owner = "root";
    group = "root";
    capabilities = "cap_perfmon+ep";
    permissions = "0755";
  };
}
