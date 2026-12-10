{ pkgs, ... }:

let
  nvidiaEnvironment = {
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __GL_VRR_ALLOWED = "1";
    NVD_BACKEND = "direct";
  };
in
{
  programs.btop.package = pkgs.btop-cuda;

  wayland.windowManager.niri.settings.environment = nvidiaEnvironment;
  programs.umbriel.settings.environment = nvidiaEnvironment;
}
