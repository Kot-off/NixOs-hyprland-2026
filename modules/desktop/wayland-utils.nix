{
  # Автозапуск приложений в сессии
  systemd.user.services = {
    "swayidle" = {
      Unit.Description = "Wayland idle manager";
      Service = {
        ExecStart = "${pkgs.swayidle}/bin/swayidle -w timeout 300 'swaylock -f' timeout 600 'hyprctl dispatch dpms off'";
        Restart = "always";
      };
      Install.WantedBy = [ "hyprland-session.target" ];
    };
    
    "cliphist" = {
      Unit.Description = "Clipboard manager";
      Service.ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store";
      Install.WantedBy = [ "hyprland-session.target" ];
    };
  };
  
  # Polkit для графических приложений
  security.polkit.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    Unit.Description = "polkit-gnome-authentication-agent-1";
    Service = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
    Install.WantedBy = [ "hyprland-session.target" ];
  };
  
  # Keyring для хранения паролей
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
}