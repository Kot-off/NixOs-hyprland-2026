{
  fonts = {
    packages = with pkgs; [
      # Nerd Fonts для иконок
      (nerdfonts.override {
        fonts = [
          "FiraCode"
          "JetBrainsMono"
          "Hack"
          "Meslo"
          "UbuntuMono"
        ];
      })
      
      # Основные шрифты
      noto-fonts
      noto-fonts-cjk
      noto-fonts-emoji
      dejavu_fonts
      liberation_ttf
      fira
      
      # Иконки
      font-awesome
      material-design-icons
      
      # Кириллица
      unifont
      cyrillic-extra
    ];
    
    fontconfig = {
      defaultFonts = {
        monospace = [ "FiraCode Nerd Font Mono" "DejaVu Sans Mono" ];
        sansSerif = [ "Noto Sans" "DejaVu Sans" ];
        serif = [ "Noto Serif" "DejaVu Serif" ];
      };
      
      hinting.enable = true;
      antialias = true;
      subpixel.rgba = "rgb";
    };
  };
}