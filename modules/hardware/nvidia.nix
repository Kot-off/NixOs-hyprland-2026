{
  services.xserver.videoDrivers = [ "nvidia" ];
  
  hardware.nvidia = {
    # Режимы
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    
    # Открытые драйверы
    open = false;
    nvidiaSettings = true;
    
    # Версия драйвера
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    
    # Prime (гибридная графика)
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };
  
  # Переменные окружения для лучшей совместимости
  environment.variables = {
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    WLR_NO_HARDWARE_CURSORS = "1";
    NVD_BACKEND = "direct";
  };
  
  # Отключить Wayland для NVIDIA (пока)
  services.xserver.displayManager.gdm.wayland = false;
}