{ lib, pkgs, ... }:

{
  # Even the regular btop build probes GPUs and can wake the GTX 1650.
  programs.btop.package = pkgs.btop.overrideAttrs (old: {
    cmakeFlags = old.cmakeFlags ++ [ (lib.cmakeBool "BTOP_GPU" false) ];
  });

  home.packages = [
    (pkgs.linkFarm "btop-cuda" {
      "bin/btop-cuda" = lib.getExe pkgs.btop-cuda;
    })

    # Mesa still lists Intel first with the stock PRIME wrapper. Select the GTX 1650
    # for Vulkan only in applications launched with nvidia-offload.
    (pkgs.writeShellScriptBin "nvidia-offload" ''
      export __NV_PRIME_RENDER_OFFLOAD=1
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export __VK_LAYER_NV_optimus=NVIDIA_only
      export MESA_VK_DEVICE_SELECT='10de:1f91!'
      exec "$@"
    '')
  ];
}
