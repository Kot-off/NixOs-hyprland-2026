{
  boot.kernelModules = [ "kvm-intel" ];
  hardware.cpu.intel.updateMicrocode = true;
  
  # Power management
  powerManagement = {
    enable = true;
    cpuFreqGovernor = "powersave";
    powertop.enable = true;
  };
  
  services = {
    thermald.enable = true;
    power-profiles-daemon.enable = false;  # Конфликтует с tlp
    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 0;
        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 80;
      };
    };
  };
  
  # Intel графические улучшения
  boot.kernelParams = [
    "i915.fastboot=1"
    "i915.enable_guc=2"
    "i915.enable_fbc=1"
    "i915.enable_psr=1"
  ];
}