{ config, pkgs, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    
    settings = {
      # Мониторы
      monitor = ",preferred,auto,1";
      
      # Автозапуск
      exec-once = [
        "waybar"
        "swww init"
        "swww img ~/Pictures/wallpaper.jpg"
        "dunst"
        "wl-paste --watch cliphist store"
      ];
      
      # Входная конфигурация
      input = {
        kb_layout = "us,ru"
        kb_options = "grp:alt_shift_toggle"
        follow_mouse = 1
        touchpad.natural_scroll = true
      };
      
      # Общие настройки
      general = {
        gaps_in = 5
        gaps_out = 10
        border_size = 2
        "col.active_border" = "rgba(33ccffee) rgba(00ff99ee) 45deg"
        "col.inactive_border" = "rgba(595959aa)"
      };
      
      # Декорации окон
      decoration = {
        rounding = 10
        blur = {
          enabled = true
          size = 3
          passes = 1
        }
        drop_shadow = true
        shadow_range = 4
        shadow_render_power = 3
        "col.shadow" = "rgba(1a1a1aee)"
      };
      
      # Анимации
      animations = {
        enabled = true
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05"
        animation = [
          "windows, 1, 7, myBezier"
          "windowsOut, 1, 7, default, popin 80%"
          "border, 1, 10, default"
          "fade, 1, 7, default"
          "workspaces, 1, 6, default"
        ];
      };
      
      # Gestures
      gestures = {
        workspace_swipe = true
        workspace_swipe_fingers = 3
      };
      
      # Layout
      dwindle = {
        pseudotile = true
        preserve_split = true
      };
      
      master = {
        new_is_master = true
      };
      
      # Биндинги
      "$mod" = "SUPER"
      
      bind = [
        # Лаунчеры
        "$mod, RETURN, exec, kitty"
        "$mod, D, exec, rofi -show drun"
        "$mod, P, exec, rofi -show power-menu -modi power-menu:rofi-power-menu"
        
        # Окна
        "$mod, Q, killactive"
        "$mod, F, fullscreen"
        "$mod, V, togglefloating"
        "$mod, J, togglesplit"
        
        # Перемещение фокуса
        "$mod, left, movefocus, l"
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"
        
        # Перемещение окон
        "$mod SHIFT, left, movewindow, l"
        "$mod SHIFT, right, movewindow, r"
        "$mod SHIFT, up, movewindow, u"
        "$mod SHIFT, down, movewindow, d"
        
        # Рабочие столы
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        
        # Перемещение окон на рабочие столы
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
        
        # Специальные рабочие столы
        "$mod, S, togglespecialworkspace, magic"
        "$mod SHIFT, S, movetoworkspace, special:magic"
        
        # Управление плеером
        ", XF86AudioPlay, exec, playerctl play-pause"
        ", XF86AudioNext, exec, playerctl next"
        ", XF86AudioPrev, exec, playerctl previous"
        
        # Громкость
        ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        
        # Яркость
        ", XF86MonBrightnessUp, exec, brightnessctl set +10%"
        ", XF86MonBrightnessDown, exec, brightnessctl set 10%-"
        
        # Скриншоты
        ", PRINT, exec, grim -g \"$(slurp)\" - | swappy -f -"
        "SHIFT, PRINT, exec, grim - | wl-copy"
        "$mod, PRINT, exec, grim -o $(hyprctl monitors -j | jq -r '.[0].name') - | wl-copy"
        
        # Управление сессией
        "$mod SHIFT, E, exit"
        "$mod SHIFT, R, exec, hyprctl reload"
        "$mod, L, exec, swaylock -f -c 000000"
      ];
      
      # Биндинги мыши
      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];
    };
    
    # Дополнительные конфигурационные файлы
    extraConfig = ''
      # Window rules
      windowrulev2 = float,class:^(pavucontrol)$
      windowrulev2 = float,class:^(nm-connection-editor)$
      windowrulev2 = float,class:^(blueman-manager)$
      windowrulev2 = float,class:^(org.gnome.Calculator)$
      windowrulev2 = float,class:^(org.gnome.Nautilus)$
      windowrulev2 = float,class:^(feh)$
      
      # Position floating windows
      windowrulev2 = center,class:^(pavucontrol)$
      windowrulev2 = size 800 500,class:^(pavucontrol)$
      
      # Fix for JetBrains IDEs
      windowrulev2 = rounding 0,class:^(jetbrains-.*)$
      
      # Gaming fullscreen
      windowrulev2 = fullscreen,class:^(steam_app_.*)$
      windowrulev2 = fullscreen,class:^(gamescope)$
      
      # Workspace assignments
      workspace = 1, monitor:DP-1, default:true
      workspace = 2, monitor:HDMI-A-1
      workspace = name:web, monitor:DP-1
      workspace = name:code, monitor:DP-1
      workspace = name:chat, monitor:HDMI-A-1
      
      # Автозапуск на определенных рабочих столах
      exec-once = [ workspace:1; kitty ]
      exec-once = [ workspace:2; firefox ]
      
      # Environment
      env = XCURSOR_SIZE,24
      env = XCURSOR_THEME,Bibata-Modern-Classic
      
      # Debug
      debug {
        damage_tracking = 2
      }
    '';
  };
}