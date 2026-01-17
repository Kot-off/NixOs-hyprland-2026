{
  imports = [ ../../modules/hardware/amd.nix ];
  
  # Оптимизации AMD
  boot.kernelParams = [ 
    "amd_pstate=active"
    "mitigations=off" 
    "quiet"
  ];
  
  # Графические драйверы AMD
  hardware.opengl = {
    extraPackages = with pkgs; [ amdvlk rocm-opencl-icd ];
    extraPackages32 = with pkgs.driversi686Linux; [ amdvlk ];
    driSupport = true;
    driSupport32Bit = true;
  };
  
  # Мощность для десктопа
  powerManagement.cpuFreqGovernor = "performance";
}