{
  imports = [ 
    ../../modules/hardware/intel.nix
    ../../modules/hardware/laptop.nix
    (if {{IS_OLED}} then ../../modules/hardware/oled.nix else {})
  ];
  
  # HiDPI настройки
  services.xserver.dpi = {{HIDPI_SCALE}} * 96;
  
  # Оптимизации энергии
  powerManagement.cpuFreqGovernor = "powersave";
  services.tlp.enable = true;
  services.auto-cpufreq.enable = true;
  
  # Intel графические драйверы
  boot.initrd.kernelModules = [ "i915" ];
  boot.kernelParams = [ "i915.force_probe=*" ];
  
  # Сенсорная панель
  services.xserver.libinput.enable = true;
}