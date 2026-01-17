{
  boot.kernelModules = [ "kvm-amd" ];
  hardware.cpu.amd.updateMicrocode = true;
  
  # AMD GPU
  hardware.opengl = {
    enable = true;
    driSupport = true;
    driSupport32Bit = true;
    extraPackages = with pkgs; [
      amdvlk
      rocm-opencl-icd
      rocm-opencl-runtime
      rocm-runtime
    ];
    extraPackages32 = with pkgs.driversi686Linux; [
      amdvlk
    ];
  };
  
  # AMD P-State драйвер
  boot.kernelParams = [
    "amd_pstate=active"
    "initcall_blacklist=acpi_cpufreq_init"
  ];
  
  # Мощность
  powerManagement.cpuFreqGovernor = "performance";
}