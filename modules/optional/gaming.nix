{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };
  
  # 32-bit библиотеки для Wine/Steam
  hardware.opengl.driSupport32Bit = true;
  hardware.pulseaudio.support32Bit = true;
  
  # Game mode
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
        softrealtime = "auto";
      };
      custom = {
        start = "${pkgs.libnotify}/bin/notify-send 'GameMode started'";
        end = "${pkgs.libnotify}/bin/notify-send 'GameMode ended'";
      };
    };
  };
  
  # Игровые пакеты
  environment.systemPackages = with pkgs; [
    # Клиенты
    lutris
    heroic
    bottles
    
    # Wine
    wineWowPackages.staging
    winetricks
    
    # Эмуляторы
    dolphin-emu
    pcsx2
    rpcs3
    
    # Утилиты
    mangohud
    goverlay
    vkBasalt
    gamescope
  ];
}