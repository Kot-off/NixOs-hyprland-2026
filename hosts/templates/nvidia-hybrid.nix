{
  imports = [ ../../modules/hardware/nvidia.nix ];
  
  # NVIDIA Optimus/Prime
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    prime = {
      sync.enable = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
    modesetting.enable = true;
    powerManagement.enable = true;
    nvidiaSettings = true;
  };
  
  # Переменные окружения для гибридной графики
  environment.variables = {
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
  };
}