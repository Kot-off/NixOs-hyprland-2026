{
  # Screen burn-in protection
  services.swayidle = {
    enable = true;
    timeouts = [
      { timeout = 180; command = "${pkgs.swaylock}/bin/swaylock -f -c 000000"; }
      { timeout = 300; command = "hyprctl dispatch dpms off"; }
      { timeout = 360; command = "systemctl suspend"; }
    ];
    events = [
      { event = "before-sleep"; command = "${pkgs.swaylock}/bin/swaylock -f"; }
    ];
  };
  
  # Тёмные темы по умолчанию
  qt = {
    enable = true;
    style = "adwaita-dark";
    platformTheme = "gnome";
  };
  
  # Автоматическая яркость (если есть датчик освещённости)
  services.autorandr.enable = true;
  
  # Pixel shifting (если поддерживается)
  services.xserver.displayManager.sessionCommands = ''
    export WLR_DRM_NO_ATOMIC=1
    export HYPRLAND_OLED_SHIFT=1
  '';
  
  # Приложения с тёмной темой
  environment.variables = {
    GTK_THEME = "Adwaita-dark";
    COLORTERM = "truecolor";
  };
}