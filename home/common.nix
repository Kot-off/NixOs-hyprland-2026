{ config, pkgs, inputs, ... }:
{
  imports = [ ./profiles/developer.nix ];
  
  home = {
    stateVersion = "24.11";
    username = "user";
    homeDirectory = "/home/user";
  };
  
  # Home Manager
  programs.home-manager = {
    enable = true;
    path = "${inputs.home-manager}/nixos";
  };
  
  # Базовые пакеты (для всех пользователей)
  home.packages = with pkgs; [
    # Браузеры
    firefox
    chromium
    brave
    
    # Коммуникация
    discord
    telegram-desktop
    element-desktop
    
    # Медиа
    spotify
    vlc
    mpv
    
    # Офис
    libreoffice
    okular
    zathura
    
    # Утилиты
    keepassxc
    bitwarden
    obsidian
    vscode
    
    # Файловый менеджер
    nemo
    pcmanfm
  ];
  
  # Переменные окружения
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "code";
    BROWSER = "firefox";
    TERMINAL = "kitty";
  };
  
  # Файлы конфигурации
  home.file = {
    ".config/nvim/init.vim".text = ''
      syntax on
      set number
      set tabstop=4
    '';
    ".bashrc".source = ./dotfiles/.bashrc;
  };
}