{
  environment.systemPackages = with pkgs; [
    # Базовые утилиты
    git git-lfs
    curl wget aria2
    vim neovim micro
    
    # Файловый менеджер и навигация
    eza bat ripgrep fd fzf
    duf ncdu tree
    ranger lf
    
    # Мониторинг системы
    fastfetch neofetch
    htop btop gotop
    iotop iftop nethogs
    
    # Сеть
    nmap mtr dnsutils
    netcat-openbsd socat
    wireguard-tools
    
    # Архивация
    unzip zip p7zip unrar
    atool libarchive
    
    # Диски и железо
    gptfdisk parted fdisk
    smartmontools hdparm
    pciutils usbutils lm_sensors
    
    # Терминальные утилиты
    tmux screen
    zsh fish
    taskwarrior timewarrior
    
    # Разработка
    gcc gnumake cmake
    python3 nodejs
    jq yq
    
    # Безопасность
    gnupg pass age
    sops sshuttle
  ];
}