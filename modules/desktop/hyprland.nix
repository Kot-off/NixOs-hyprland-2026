{
  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    withUWSM = true;  # Universal Wayland Session Manager
  };
  
  # Графический стек (критично для совместимости)
  hardware.graphics = let
    hyprPkgs = inputs.hyprland.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    enable = true;
    package = hyprPkgs.mesa.drivers;
    enable32Bit = true;
    package32 = hyprPkgs.pkgsi686Linux.mesa.drivers;
    extraPackages = with hyprPkgs; [
      vaapiIntel
      vaapiVdpau
      libvdpau-va-gl
      intel-media-driver
    ];
  };
  
  # Wayland переменные окружения
  environment.sessionVariables = {
    # Electron apps на Wayland
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    
    # XWayland совместимость
    GDK_BACKEND = "wayland,x11";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    
    # Основные
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";
    
    # NVIDIA
    WLR_NO_HARDWARE_CURSORS = "1";
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
  };
  
  # Пакеты для десктопа
  environment.systemPackages = with pkgs; [
    # Терминалы
    kitty foot alacritty
    wezterm
    
    # Панели и лаунчеры
    waybar eww ags
    rofi-wayland wofi
    fuzzel tofi
    
    # Обои и скриншоты
    swww hyprpaper
    grim slurp swappy
    wl-clipboard cliphist
    
    # Уведомления
    dunst mako
    
    # Блокировщик экрана
    swaylock swayidle
    
    # Информация о системе
    nwg-bar nwg-drawer
    
    # Вспомогательные утилиты Wayland
    wlroots
    wayland-protocols
    wayland-utils
    wtype wlrctl
  ];
  
  # Сервисы для Wayland
  services.dbus.enable = true;
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}