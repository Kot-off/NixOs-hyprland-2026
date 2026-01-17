{
  # Звуковая подсистема (PipeWire)
  sound.enable = true;
  hardware.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };
  
  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  
  # Печать
  services.printing.enable = true;
  services.avahi.enable = true;
  
  # Файловые системы
  boot.supportedFilesystems = [ "ntfs" "btrfs" "ext4" ];
}