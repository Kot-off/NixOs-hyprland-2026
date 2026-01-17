# Базовая конфигурация для всех систем
{
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };
  
  networking = {
    hostName = "nixos";
    useDHCP = false;
    interfaces.eth0.useDHCP = true;
  };
  
  time.timeZone = "Europe/Moscow";
  i18n.defaultLocale = "en_US.UTF-8";
  
  services = {
    openssh.enable = true;
    tailscale.enable = true;
  };
  
  users.mutableUsers = false;
  system.stateVersion = "24.11";
}