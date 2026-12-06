{ lib, ... }:
{
  den.aspects.system.hardware.gpu = {
    amd = {
      nixos = {
        hardware.graphics.enable = true;
        boot.initrd.kernelModules = [ "amdgpu" ];
        powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";
      };
    };

    nvidia = {
      nixos =
        { config, ... }:
        {
          services.xserver.videoDrivers = [ "nvidia" ];

          hardware.graphics = {
            enable = true;
            enable32Bit = true;
          };

          boot.initrd.kernelModules = [
            "nvidia"
            "nvidia_modeset"
            "nvidia_drm"
          ];

          hardware.nvidia = {
            open = true;
            nvidiaSettings = true;
            package = config.boot.kernelPackages.nvidiaPackages.latest;
            powerManagement.enable = true;
            modesetting.enable = true;
          };

          # Disable NVIDIA Wayland Explicit Sync to prevent an RssAnon memory leak in libnvidia-eglcore.
          environment.sessionVariables.__NV_DISABLE_EXPLICIT_SYNC = "1";
        };

      homeManager = {
        home.sessionVariables = {
          LIBVA_DRIVER_NAME = "nvidia";
          NVD_BACKEND = "direct";
          # Disable NVIDIA Wayland Explicit Sync to prevent an RssAnon memory leak in libnvidia-eglcore.
          __NV_DISABLE_EXPLICIT_SYNC = "1";
        };
      };
    };
  };
}
