# Graphics drivers and hardware video decoding (VA-API) for the GPU in settings.system.gpu.
{
  pkgs,
  lib,
  settings,
  ...
}:
let
  gpu = settings.system.gpu;
  nv = settings.system.nvidia;
in
lib.mkMerge [
  {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  }

  (lib.mkIf (gpu == "amd") {
    services.xserver.videoDrivers = [ "amdgpu" ];
    hardware.amdgpu.initrd.enable = true;
    # Mesa already ships VA-API (radeonsi) and Vulkan (RADV). This adds OpenCL.
    hardware.graphics.extraPackages = [ pkgs.rocmPackages.clr.icd ];
    environment.sessionVariables.LIBVA_DRIVER_NAME = "radeonsi";
    environment.systemPackages = with pkgs; [
      nvtop
      clinfo
    ];
  })

  (lib.mkIf (gpu == "intel") {
    hardware.graphics.extraPackages = with pkgs; [
      intel-media-driver # VA-API, Broadwell (2014) and newer
      vpl-gpu-rt # Quick Sync for OBS/ffmpeg, Tiger Lake and newer
    ];
    environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
    environment.systemPackages = [ pkgs.nvtop ];
  })

  (lib.mkIf (gpu == "nvidia") {
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      modesetting.enable = true; # required by Wayland
      powerManagement.enable = true;
      inherit (nv) open;
      nvidiaSettings = true;
      prime = lib.mkIf nv.prime {
        offload.enable = true;
        offload.enableOffloadCmd = true; # run `nvidia-offload <program>` to use the NVIDIA GPU
        intelBusId = lib.mkIf (nv.intelBusId != "") nv.intelBusId;
        amdgpuBusId = lib.mkIf (nv.amdgpuBusId != "") nv.amdgpuBusId;
        inherit (nv) nvidiaBusId;
      };
    };
    hardware.graphics.extraPackages = [ pkgs.nvidia-vaapi-driver ];
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };
    environment.systemPackages = [ pkgs.nvtop ];
  })

  {
    assertions = [
      {
        assertion = !(gpu == "nvidia" && nv.prime) || nv.nvidiaBusId != "";
        message = "settings.toml: system.nvidia.prime needs system.nvidia.nvidiaBusId (see `lspci | grep -E 'VGA|3D'`).";
      }
      {
        assertion = settings.system.boot != "bios" || settings.system.grubDevice != "";
        message = "settings.toml: system.boot = \"bios\" needs system.grubDevice, for example \"/dev/sda\".";
      }
    ];
  }
]
