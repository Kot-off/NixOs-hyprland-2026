#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# УСТАНОВЩИК NIXOS + HYPRLAND 2026
# Полная автоматическая установка с адаптацией под железо
# ==============================================================================

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Конфигурация по умолчанию
USERNAME="user"
HOSTNAME="nixos-hyprland"
DISK=""
ENCRYPT=false
AUTO_MODE=false
SWAP_SIZE="8G"
LUKS_KEYFILE=""
TIMEZONE="Europe/Moscow"
LOCALE="en_US.UTF-8"
KEYMAP="us"

# Переменные состояния
STEP=1
TOTAL_STEPS=8

# Логирование
log() { echo -e "${GREEN}[✓]${NC} $1"; }
info() { echo -e "${BLUE}[i]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }
step() { echo -e "${MAGENTA}[$STEP/$TOTAL_STEPS]${NC} $1"; STEP=$((STEP + 1)); }

# ==============================================================================
# ВАЛИДАЦИЯ И ПРОВЕРКИ
# ==============================================================================

check_livecd() {
    info "Проверка окружения..."
    
    # Проверяем что мы в NixOS LiveCD
    if [[ ! -f /etc/os-release ]] || ! grep -q "NixOS" /etc/os-release; then
        error "Этот скрипт должен запускаться из NixOS LiveCD!"
    fi
    
    # Проверяем права
    if [[ $EUID -ne 0 ]]; then
        error "Запустите скрипт с sudo!"
    fi
    
    # Проверяем интернет
    if ! ping -c 1 -W 2 google.com &> /dev/null && \
       ! ping -c 1 -W 2 1.1.1.1 &> /dev/null; then
        warn "Нет подключения к интернету. Некоторые функции могут не работать."
        read -rp "Продолжить без интернета? (y/N): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && error "Установка отменена"
    fi
    
    log "Окружение проверено"
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --auto)
                AUTO_MODE=true
                shift
                ;;
            --encrypt)
                ENCRYPT=true
                shift
                ;;
            --drive=*)
                DISK="${1#*=}"
                shift
                ;;
            --host=*)
                HOSTNAME="${1#*=}"
                shift
                ;;
            --user=*)
                USERNAME="${1#*=}"
                shift
                ;;
            --swap=*)
                SWAP_SIZE="${1#*=}"
                shift
                ;;
            --timezone=*)
                TIMEZONE="${1#*=}"
                shift
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                error "Неизвестный аргумент: $1"
                ;;
        esac
    done
}

show_help() {
    cat << EOF
Установка NixOS + Hyprland 2026

Использование: sudo ./install.sh [опции]

Опции:
  --auto                    Автоматический режим (все по умолчанию)
  --encrypt                 Включить LUKS шифрование диска
  --drive=/dev/sdX          Указать диск для установки
  --host=имя               Имя хоста (по умолчанию: nixos-hyprland)
  --user=имя               Имя пользователя (по умолчанию: user)
  --swap=размер           Размер swap раздела (по умолчанию: 8G)
  --timezone=зонв          Часовой пояс (по умолчанию: Europe/Moscow)
  --help, -h               Показать эту справку

Примеры:
  sudo ./install.sh --auto
  sudo ./install.sh --encrypt --drive=/dev/nvme0n1 --host=my-pc
  sudo ./install.sh --user=alex --swap=16G --timezone=America/New_York

Примечание:
  В автоматическом режиме будут использованы настройки по умолчанию.
  Все данные на выбранном диске будут удалены!
EOF
}

# ==============================================================================
# ВЫБОР И ПОДГОТОВКА ДИСКА
# ==============================================================================

select_disk() {
    step "Выбор диска для установки"
    
    # Если диск уже указан
    if [[ -n "$DISK" ]]; then
        if [[ ! -b "$DISK" ]]; then
            error "Диск $DISK не найден!"
        fi
        info "Используется указанный диск: $DISK"
        return
    fi
    
    # Показываем доступные диски
    info "Доступные диски:"
    echo ""
    
    if command -v lsblk &> /dev/null; then
        lsblk -d -o NAME,SIZE,TYPE,ROTA,TRAN,MODEL | grep -v "loop"
        echo ""
    else
        # Альтернативный метод
        fdisk -l 2>/dev/null | grep "Disk /dev/" | head -10
        echo ""
    fi
    
    # В автоматическом режиме выбираем лучший диск
    if $AUTO_MODE; then
        select_best_disk_auto
    else
        select_disk_interactive
    fi
    
    # Финальная проверка
    if [[ ! -b "$DISK" ]]; then
        error "Диск $DISK не найден или недоступен!"
    fi
}

select_best_disk_auto() {
    info "Автоматический выбор лучшего диска..."
    
    # Ищем NVMe
    for disk in /dev/nvme*n*; do
        if [[ -b "$disk" ]]; then
            DISK="$disk"
            info "Выбран NVMe диск: $DISK"
            return
        fi
    done
    
    # Ищем SSD (по отсутствию вращения)
    if command -v lsblk &> /dev/null; then
        SSD_DISK=$(lsblk -d -o NAME,ROTA | grep "disk" | grep "0" | head -1 | awk '{print "/dev/"$1}')
        if [[ -n "$SSD_DISK" && -b "$SSD_DISK" ]]; then
            DISK="$SSD_DISK"
            info "Выбран SSD диск: $DISK"
            return
        fi
    fi
    
    # Иначе первый доступный диск
    for disk in /dev/sd* /dev/vd* /dev/xvd*; do
        if [[ -b "$disk" && ! "$disk" =~ [0-9]$ ]]; then
            DISK="$disk"
            info "Выбран диск: $DISK"
            return
        fi
    done
    
    error "Не удалось найти подходящий диск!"
}

select_disk_interactive() {
    read -rp "Введите диск для установки (например, /dev/nvme0n1): " DISK
    
    # Добавляем /dev/ если нужно
    if [[ ! "$DISK" =~ ^/dev/ ]]; then
        DISK="/dev/$DISK"
    fi
    
    # Проверяем существование
    if [[ ! -b "$DISK" ]]; then
        warn "Диск $DISK не найден!"
        select_disk_interactive
        return
    fi
    
    # Предупреждение о потере данных
    warn "ВНИМАНИЕ: Все данные на $DISK будут удалены!"
    read -rp "Вы уверены? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Попробуем снова..."
        DISK=""
        select_disk_interactive
    fi
}

# ==============================================================================
# РАЗМЕТКА ДИСКА
# ==============================================================================

partition_disk() {
    step "Разметка диска $DISK"
    
    # Удаляем все существующие разделы
    info "Очистка диска..."
    wipefs -a -f "$DISK" 2>/dev/null || true
    dd if=/dev/zero of="$DISK" bs=1M count=100 2>/dev/null || true
    
    # Создаем новую таблицу разделов GPT
    info "Создание GPT таблицы..."
    parted "$DISK" -- mklabel gpt --script
    
    if $ENCRYPT; then
        partition_with_encryption
    else
        partition_without_encryption
    fi
    
    log "Диск успешно разметен"
}

partition_with_encryption() {
    info "Создание разделов с LUKS шифрованием..."
    
    # 1. EFI раздел (512MB)
    parted "$DISK" -- mkpart ESP fat32 1MiB 513MiB --script
    parted "$DISK" -- set 1 esp on --script
    
    # 2. Загрузочный раздел (1GB, будет зашифрован)
    parted "$DISK" -- mkpart primary 513MiB 1.5GiB --script
    
    # 3. Корневой раздел (оставшееся место минус swap)
    ROOT_END="100%"
    if [[ "$SWAP_SIZE" != "0" ]]; then
        # Вычисляем конец корневого раздела
        ROOT_END="-${SWAP_SIZE}"
    fi
    parted "$DISK" -- mkpart primary 1.5GiB "$ROOT_END" --script
    
    # 4. Swap раздел (если нужен)
    if [[ "$SWAP_SIZE" != "0" ]]; then
        parted "$DISK" -- mkpart primary linux-swap "$ROOT_END" 100% --script
    fi
    
    # Форматируем EFI раздел
    mkfs.fat -F 32 -n BOOT "${DISK}p1"
    
    # Настраиваем LUKS
    setup_luks_encryption
}

partition_without_encryption() {
    info "Создание разделов без шифрования..."
    
    # 1. EFI раздел (512MB)
    parted "$DISK" -- mkpart ESP fat32 1MiB 513MiB --script
    parted "$DISK" -- set 1 esp on --script
    
    # 2. Корневой раздел (оставшееся место минус swap)
    ROOT_END="100%"
    if [[ "$SWAP_SIZE" != "0" ]]; then
        ROOT_END="-${SWAP_SIZE}"
    fi
    parted "$DISK" -- mkpart primary ext4 513MiB "$ROOT_END" --script
    
    # 3. Swap раздел (если нужен)
    if [[ "$SWAP_SIZE" != "0" ]]; then
        parted "$DISK" -- mkpart primary linux-swap "$ROOT_END" 100% --script
    fi
    
    # Форматируем разделы
    mkfs.fat -F 32 -n BOOT "${DISK}p1"
    mkfs.ext4 -F -L nixos "${DISK}p2"
    
    if [[ "$SWAP_SIZE" != "0" ]]; then
        mkswap -L swap "${DISK}p3"
        swapon "${DISK}p3"
    fi
    
    # Монтируем разделы
    mount "/dev/disk/by-label/nixos" /mnt
    mkdir -p /mnt/boot
    mount "/dev/disk/by-label/BOOT" /mnt/boot
}

setup_luks_encryption() {
    info "Настройка LUKS шифрования..."
    
    # Зашифровываем корневой раздел
    cryptsetup luksFormat --type luks2 "${DISK}p3"
    
    # Открываем зашифрованный раздел
    cryptsetup open "${DISK}p3" cryptroot
    
    # Форматируем зашифрованный раздел
    mkfs.ext4 -F -L nixos /dev/mapper/cryptroot
    
    # Форматируем загрузочный раздел
    mkfs.ext4 -F -L boot "${DISK}p2"
    
    # Форматируем swap (если есть)
    if [[ "$SWAP_SIZE" != "0" ]]; then
        mkswap -L swap "${DISK}p4"
        swapon "${DISK}p4"
    fi
    
    # Монтируем разделы
    mount /dev/mapper/cryptroot /mnt
    mkdir -p /mnt/boot
    mount "/dev/disk/by-label/boot" /mnt/boot
    mkdir -p /mnt/boot/efi
    mount "/dev/disk/by-label/BOOT" /mnt/boot/efi
}

# ==============================================================================
# КОНФИГУРАЦИЯ NIXOS
# ==============================================================================

generate_configuration() {
    step "Генерация конфигурации NixOS"
    
    # Создаем базовую конфигурацию
    info "Создание базовой конфигурации..."
    nixos-generate-config --root /mnt --no-filesystems
    
    # Создаем структуру каталогов
    mkdir -p /mnt/etc/nixos/{hosts,modules,home}
    
    # Копируем нашу конфигурацию
    info "Копирование конфигурации..."
    
    if [[ -d "./hosts" ]]; then
        cp -r ./hosts/* /mnt/etc/nixos/hosts/ 2>/dev/null || true
    fi
    
    if [[ -d "./modules" ]]; then
        cp -r ./modules/* /mnt/etc/nixos/modules/ 2>/dev/null || true
    fi
    
    if [[ -d "./home" ]]; then
        cp -r ./home/* /mnt/etc/nixos/home/ 2>/dev/null || true
    fi
    
    if [[ -f "./flake.nix" ]]; then
        cp ./flake.nix /mnt/etc/nixos/
    fi
    
    # Создаем основной configuration.nix
    create_main_config
    
    # Настраиваем flake
    configure_flake
    
    log "Конфигурация сгенерирована"
}

create_main_config() {
    cat > /mnt/etc/nixos/configuration.nix << EOF
# Генерация конфигурации NixOS
# Создано установщиком NixOS + Hyprland 2026

{ config, pkgs, ... }:

{
  imports = [ ./flake.nix ];

  # Базовая конфигурация
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
    efi.efiSysMountPoint = "/boot/efi";
  };

  networking.hostName = "${HOSTNAME}";
  networking.networkmanager.enable = true;

  # Включить flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Часовой пояс и локаль
  time.timeZone = "${TIMEZONE}";
  i18n.defaultLocale = "${LOCALE}";
  console.keyMap = "${KEYMAP}";

  # Пользователи
  users.users.${USERNAME} = {
    isNormalUser = true;
    description = "Основной пользователь";
    extraGroups = [ "networkmanager" "wheel" "docker" "libvirtd" ];
    initialPassword = "nixos"; # Сменить при первом входе!
    shell = pkgs.zsh;
  };

  # Разрешить sudo без пароля для wheel группы
  security.sudo.extraRules = [
    {
      users = [ "${USERNAME}" ];
      commands = [
        { command = "ALL"; options = [ "NOPASSWD" ]; }
      ];
    }
  ];

  # Звук (PipeWire)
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

  # Файловые системы
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "ext4";
  };

  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-label/BOOT";
    fsType = "vfat";
  };

  $($ENCRYPT && echo 'boot.initrd.luks.devices = {
    cryptroot = {
      device = "/dev/disk/by-partlabel/cryptroot";
      preLVM = true;
      allowDiscards = true;
    };
  };')

  $([[ "$SWAP_SIZE" != "0" ]] && echo 'swapDevices = [ { device = "/dev/disk/by-label/swap"; } ];')

  system.stateVersion = "24.11";
}
EOF
}

configure_flake() {
    # Если нет flake.nix, создаем минимальный
    if [[ ! -f /mnt/etc/nixos/flake.nix ]]; then
        cat > /mnt/etc/nixos/flake.nix << EOF
{
  description = "NixOS + Hyprland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    home-manager.url = "github:nix-community/home-manager";
  };

  outputs = { self, nixpkgs, hyprland, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      username = "${USERNAME}";
    in
    {
      nixosConfigurations.${HOSTNAME} = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          hyprland.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.\${username} = import ./home/common.nix;
          }
        ];
      };
    };
}
EOF
    fi
}

# ==============================================================================
# УСТАНОВКА СИСТЕМЫ
# ==============================================================================

install_system() {
    step "Установка NixOS"
    
    info "Установка системы с конфигурацией..."
    
    # Устанавливаем систему
    if [[ -f /mnt/etc/nixos/flake.nix ]]; then
        nixos-install --flake "/mnt/etc/nixos#${HOSTNAME}" --no-root-passwd
    else
        nixos-install --no-root-passwd
    fi
    
    # Настраиваем пользователя
    setup_user_environment
    
    log "Установка завершена"
}

setup_user_environment() {
    info "Настройка пользовательского окружения..."
    
    # Копируем dotfiles если есть
    if [[ -d "./dotfiles" ]]; then
        mkdir -p "/mnt/home/${USERNAME}/.config"
        cp -r ./dotfiles/* "/mnt/home/${USERNAME}/.config/" 2>/dev/null || true
    fi
    
    # Настраиваем владельца файлов
    chown -R 1000:100 "/mnt/home/${USERNAME}" 2>/dev/null || true
    
    # Создаем симлинк на конфигурацию
    ln -sf /etc/nixos "/mnt/home/${USERNAME}/nixos-config" 2>/dev/null || true
}

# ==============================================================================
# ФИНАЛЬНАЯ НАСТРОЙКА
# ==============================================================================

post_installation() {
    step "Финальная настройка"
    
    echo ""
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}                 УСТАНОВКА УСПЕШНО ЗАВЕРШЕНА!                  ${NC}"
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    show_post_install_info
}

show_post_install_info() {
    cat << EOF
${WHITE}🎉 ПОЗДРАВЛЯЕМ! Установка завершена успешно!${NC}

${WHITE}📋 Информация о системе:${NC}
  • Хост: ${HOSTNAME}
  • Пользователь: ${USERNAME}
  • Пароль: nixos (смените при первом входе!)
  • Диск: ${DISK}
  • Шифрование: $($ENCRYPT && echo "Да" || echo "Нет")

${WHITE}🚀 Первые шаги после перезагрузки:${NC}
  1. Перезагрузитесь: ${CYAN}reboot${NC}
  2. Войдите под пользователем: ${USERNAME}
  3. Смените пароль: ${CYAN}passwd${NC}
  4. Обновите систему: ${CYAN}sudo nixos-rebuild switch${NC}

${WHITE}🎮 Горячие клавиши Hyprland:${NC}
  • ${CYAN}Super + Enter${NC} - Терминал
  • ${CYAN}Super + D${NC} - Лаунчер приложений
  • ${CYAN}Super + Q${NC} - Закрыть окно
  • ${CYAN}Super + P${NC} - Меню питания

${WHITE}🔧 Управление конфигурацией:${NC}
  • Конфиги находятся в: ${CYAN}~/nixos-config/${NC}
  • Изменить конфиг: ${CYAN}sudo nvim /etc/nixos/configuration.nix${NC}
  • Применить изменения: ${CYAN}sudo nixos-rebuild switch${NC}
  • Поиск пакетов: ${CYAN}nix search nixpkgs имя-пакета${NC}

${WHITE}🛠️ Полезные команды:${NC}
  • Обновить систему: ${CYAN}sudo nixos-rebuild switch --upgrade${NC}
  • Очистить кэш: ${CYAN}sudo nix-collect-garbage -d${NC}
  • Просмотреть логи: ${CYAN}journalctl -f${NC}
  • Мониторинг системы: ${CYAN}btop${NC}

EOF
    
    if $ENCRYPT; then
        echo -e "${YELLOW}🔒 ВНИМАНИЕ: Включено шифрование диска!${NC}"
        echo "При каждой загрузке нужно будет вводить пароль LUKS."
        echo ""
    fi
    
    echo -e "${WHITE}📚 Дополнительная помощь:${NC}"
    echo "  • Документация NixOS: https://nixos.org/learn"
    echo "  • Wiki Hyprland: https://wiki.hyprland.org"
    echo "  • Сообщество NixOS RU: https://t.me/nixos_ru"
    echo ""
    echo -e "${GREEN}Счастливой работы с NixOS + Hyprland! 🎉${NC}"
}

# ==============================================================================
# ГЛАВНАЯ ФУНКЦИЯ
# ==============================================================================

main() {
    clear
    
    echo -e "${MAGENTA}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║          УСТАНОВЩИК NIXOS + HYPRLAND 2026                      ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    # Проверяем аргументы
    parse_args "$@"
    
    # Показываем информацию о режиме
    if $AUTO_MODE; then
        info "Режим: АВТОМАТИЧЕСКИЙ"
        warn "Все настройки будут выбраны автоматически!"
    else
        info "Режим: ИНТЕРАКТИВНЫЙ"
    fi
    
    echo ""
    
    # Выполняем установку
    check_livecd
    select_disk
    partition_disk
    generate_configuration
    install_system
    post_installation
}

# Обработка прерывания
trap 'echo -e "\n${RED}Установка прервана!${NC}"; exit 1' INT

# Запускаем установку
main "$@"