
---

# 🔧 hardware-detector.sh

```bash
#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# УМНЫЙ ДЕТЕКТОР ЖЕЛЕЗА ДЛЯ NIXOS + HYPRLAND
# Автоматически определяет характеристики системы для оптимальной конфигурации
# ==============================================================================

# Цвета для красивого вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Переменные для результатов анализа
CPU_TYPE=""           # "intel", "amd", "unknown"
CPU_GEN=""            # "11th", "ryzen7", etc
CPU_CORES=0
GPU_TYPE=""           # "nvidia", "amd", "intel", "unknown"
GPU_HYBRID="false"    # "true" если есть и iGPU и dGPU
GPU_MODEL=""
DEVICE_TYPE=""        # "laptop", "desktop"
LAPTOP_VENDOR=""
LAPTOP_MODEL=""
HIDPI_SCALE="1.0"     # "1.0", "1.25", "1.5", "2.0"
IS_OLED="false"
RESOLUTION=""
TOTAL_MEM_GB=0
MEM_TYPE=""
DISK_TYPE=""          # "nvme", "ssd", "hdd"
RECOMMENDED_DISK=""
TEMPLATE=""

# Логирование
log() { echo -e "${GREEN}[✓]${NC} $1"; }
info() { echo -e "${BLUE}[i]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }
debug() { echo -e "${CYAN}[DEBUG]${NC} $1"; }

# Хелпер функция для проверки команд
check_command() {
    if ! command -v "$1" &> /dev/null; then
        warn "Команда '$1' не найдена, устанавливаем..."
        nix-shell -p "$1" --run "true"
    fi
}

# ==============================================================================
# ОСНОВНЫЕ ФУНКЦИИ ОПРЕДЕЛЕНИЯ
# ==============================================================================

detect_cpu() {
    info "🔍 Определение процессора..."
    
    if [[ -f /proc/cpuinfo ]]; then
        CPU_VENDOR=$(grep -m1 "vendor_id" /proc/cpuinfo | awk '{print $3}' || echo "unknown")
        CPU_MODEL=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | xargs || echo "unknown")
        CPU_CORES=$(nproc 2>/dev/null || echo 1)
        
        case $CPU_VENDOR in
            "GenuineIntel")
                CPU_TYPE="intel"
                # Определение поколения Intel
                if [[ "$CPU_MODEL" =~ [Ii]ntel.*[Cc]ore.*i[3579]-[0-9]{4} ]]; then
                    CPU_GEN=$(echo "$CPU_MODEL" | grep -oE "i[3579]-[0-9]{4}" | cut -d- -f1)
                elif [[ "$CPU_MODEL" =~ "11th" ]]; then
                    CPU_GEN="11th"
                elif [[ "$CPU_MODEL" =~ "12th" ]]; then
                    CPU_GEN="12th"
                elif [[ "$CPU_MODEL" =~ "13th" ]]; then
                    CPU_GEN="13th"
                elif [[ "$CPU_MODEL" =~ "14th" ]]; then
                    CPU_GEN="14th"
                else
                    CPU_GEN="unknown"
                fi
                log "Процессор: Intel $CPU_MODEL ($CPU_GEN, $CPU_CORES ядер)"
                ;;
                
            "AuthenticAMD")
                CPU_TYPE="amd"
                # Определение серии AMD
                if [[ "$CPU_MODEL" =~ [Rr]yzen.*[3579] ]]; then
                    CPU_GEN=$(echo "$CPU_MODEL" | grep -oE "[Rr]yzen.?[3579]" | sed 's/ //g' | tr '[:upper:]' '[:lower:]')
                elif [[ "$CPU_MODEL" =~ "Ryzen 7" ]]; then
                    CPU_GEN="ryzen7"
                elif [[ "$CPU_MODEL" =~ "Ryzen 5" ]]; then
                    CPU_GEN="ryzen5"
                elif [[ "$CPU_MODEL" =~ "Ryzen 9" ]]; then
                    CPU_GEN="ryzen9"
                else
                    CPU_GEN="unknown"
                fi
                log "Процессор: AMD $CPU_MODEL ($CPU_GEN, $CPU_CORES ядер)"
                ;;
                
            *)
                CPU_TYPE="unknown"
                CPU_GEN="unknown"
                warn "Неизвестный процессор: $CPU_VENDOR"
                ;;
        esac
    else
        warn "Не могу прочитать /proc/cpuinfo"
        CPU_TYPE="unknown"
    fi
}

detect_gpu() {
    info "🎮 Определение графики..."
    
    check_command "lspci"
    
    # Проверяем NVIDIA
    if lspci 2>/dev/null | grep -qi "nvidia"; then
        GPU_TYPE="nvidia"
        GPU_MODEL=$(lspci | grep -i "nvidia" | head -1 | cut -d: -f3 | xargs)
        
        # Проверяем гибридную графику (Optimus/Prime)
        if lspci | grep -qi "intel.*display\|vga.*intel"; then
            GPU_HYBRID="true"
            log "Обнаружена гибридная графика: NVIDIA + Intel"
        elif lspci | grep -qi "amd.*display\|vga.*amd"; then
            GPU_HYBRID="true"
            log "Обнаружена гибридная графика: NVIDIA + AMD"
        fi
        
    # Проверяем Intel
    elif lspci 2>/dev/null | grep -qi "intel.*display\|vga.*intel"; then
        GPU_TYPE="intel"
        GPU_MODEL=$(lspci | grep -i "intel" | grep -i "display\|vga" | head -1 | cut -d: -f3 | xargs)
        
        if [[ "$GPU_MODEL" =~ "Iris Xe" ]]; then
            log "Графика: Intel Iris Xe"
        elif [[ "$GPU_MODEL" =~ "UHD Graphics" ]]; then
            log "Графика: Intel UHD Graphics"
        fi
        
    # Проверяем AMD
    elif lspci 2>/dev/null | grep -qi "amd.*display\|vga.*amd\|radeon"; then
        GPU_TYPE="amd"
        GPU_MODEL=$(lspci | grep -i "amd\|radeon" | head -1 | cut -d: -f3 | xargs)
        
        if [[ "$GPU_MODEL" =~ "Radeon RX" ]]; then
            log "Графика: AMD Radeon RX"
        fi
        
    else
        GPU_TYPE="unknown"
        warn "Не могу определить графический процессор"
    fi
    
    [[ -n "$GPU_MODEL" ]] && log "Модель GPU: $GPU_MODEL"
}

detect_device_type() {
    info "💻 Определение типа устройства..."
    
    # Проверяем наличие батареи
    if [[ -d /sys/class/power_supply/ ]]; then
        if ls /sys/class/power_supply/ | grep -qi "BAT"; then
            DEVICE_TYPE="laptop"
            
            # Определяем производителя ноутбука
            if [[ -f /sys/devices/virtual/dmi/id/sys_vendor ]]; then
                LAPTOP_VENDOR=$(cat /sys/devices/virtual/dmi/id/sys_vendor 2>/dev/null || echo "unknown")
                LAPTOP_MODEL=$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo "unknown")
                
                # Очищаем строки от лишних символов
                LAPTOP_VENDOR=$(echo "$LAPTOP_VENDOR" | tr -d '\n\r' | xargs)
                LAPTOP_MODEL=$(echo "$LAPTOP_MODEL" | tr -d '\n\r' | xargs)
                
                log "Производитель: $LAPTOP_VENDOR"
                log "Модель: $LAPTOP_MODEL"
            fi
        else
            DEVICE_TYPE="desktop"
        fi
    else
        # Альтернативные методы
        check_command "dmidecode"
        if dmidecode -s system-product-name 2>/dev/null | grep -qi "laptop\|notebook\|ultrabook"; then
            DEVICE_TYPE="laptop"
            log "Определено по DMI: ноутбук"
        else
            DEVICE_TYPE="desktop"
            log "Определено по DMI: настольный ПК"
        fi
    fi
    
    log "Тип устройства: $DEVICE_TYPE"
}

detect_display() {
    info "🖥️ Определение характеристик экрана..."
    
    # Пытаемся определить через разные методы
    
    # Метод 1: через EDID (самый надежный)
    if [[ -d /sys/class/drm/ ]]; then
        for card in /sys/class/drm/card*-*; do
            if [[ -f "$card/edid" ]]; then
                RESOLUTION=$(parse-edid < "$card/edid" 2>/dev/null | grep -i "display size" | head -1)
                if [[ -n "$RESOLUTION" ]]; then
                    debug "Найден EDID: $RESOLUTION"
                    break
                fi
            fi
        done
    fi
    
    # Метод 2: через xrandr (если есть X11/Wayland)
    if command -v xrandr &> /dev/null && [[ -n ${DISPLAY:-} ]] || [[ -n ${WAYLAND_DISPLAY:-} ]]; then
        if xrandr --current 2>/dev/null | grep -q " connected"; then
            SCREEN_INFO=$(xrandr --current | grep -w connected | head -1)
            RESOLUTION=$(echo "$SCREEN_INFO" | grep -oE "[0-9]+x[0-9]+" | head -1)
            
            if [[ -n "$RESOLUTION" ]]; then
                WIDTH=$(echo "$RESOLUTION" | cut -dx -f1)
                HEIGHT=$(echo "$RESOLUTION" | cut -dx -f2)
                
                # Определяем HiDPI на основе разрешения и типичных диагоналей
                if [[ $WIDTH -ge 3840 ]]; then
                    HIDPI_SCALE="2.0"        # 4K на 13-15"
                elif [[ $WIDTH -ge 2880 ]]; then
                    HIDPI_SCALE="1.5"        # 3K на 14"
                elif [[ $WIDTH -ge 2560 && $HEIGHT -ge 1440 ]]; then
                    HIDPI_SCALE="1.25"       # QHD
                elif [[ $WIDTH -ge 1920 && $HEIGHT -ge 1080 && $WIDTH -le 2560 ]]; then
                    HIDPI_SCALE="1.0"        # FHD
                else
                    HIDPI_SCALE="1.0"
                fi
                
                log "Разрешение экрана: ${RESOLUTION}"
                log "Рекомендуемый масштаб HiDPI: ${HIDPI_SCALE}"
            fi
        fi
    fi
    
    # Проверяем OLED по модели ноутбука
    if [[ "$LAPTOP_MODEL" =~ "OLED" ]] || \
       [[ "$LAPTOP_VENDOR" =~ "Dell XPS" ]] || \
       [[ "$LAPTOP_MODEL" =~ "MacBook" ]] || \
       [[ "$LAPTOP_MODEL" =~ "ThinkPad X1" ]]; then
        IS_OLED="true"
        log "Обнаружен OLED дисплей (определено по модели)"
    fi
}

detect_memory() {
    info "🧠 Определение памяти..."
    
    if [[ -f /proc/meminfo ]]; then
        TOTAL_MEM=$(grep "MemTotal" /proc/meminfo | awk '{print $2}')
        TOTAL_MEM_GB=$((TOTAL_MEM / 1024 / 1024))
        
        # Определяем тип памяти
        if [[ -f /sys/devices/system/edac/mc/mc0/sdram_dimm_type ]]; then
            MEM_TYPE=$(cat /sys/devices/system/edac/mc/mc0/sdram_dimm_type)
        elif command -v dmidecode &> /dev/null; then
            MEM_TYPE=$(dmidecode -t memory 2>/dev/null | grep -i "Type:" | head -1 | cut -d: -f2 | xargs || echo "unknown")
        else
            MEM_TYPE="unknown"
        fi
        
        log "Оперативная память: ${TOTAL_MEM_GB} GB ($MEM_TYPE)"
    else
        warn "Не могу определить память"
    fi
}

detect_disks() {
    info "💾 Определение накопителей..."
    
    check_command "lsblk"
    
    # Ищем диски
    DISKS=$(lsblk -d -o NAME,SIZE,TYPE,ROTA,TRAN 2>/dev/null | grep -v "loop" | grep "disk" || true)
    
    if [[ -n "$DISKS" ]]; then
        # Предпочитаем NVMe, потом SSD
        while IFS= read -r line; do
            DISK_NAME=$(echo "$line" | awk '{print $1}')
            DISK_ROTA=$(echo "$line" | awk '{print $4}')
            DISK_TRAN=$(echo "$line" | awk '{print $5}' 2>/dev/null || echo "")
            
            if [[ "$DISK_TRAN" == "nvme" ]]; then
                RECOMMENDED_DISK="/dev/$DISK_NAME"
                DISK_TYPE="nvme"
                log "Обнаружен NVMe диск: $DISK_NAME"
                break
            elif [[ "$DISK_ROTA" == "0" ]]; then
                RECOMMENDED_DISK="/dev/$DISK_NAME"
                DISK_TYPE="ssd"
                log "Обнаружен SSD диск: $DISK_NAME"
                break
            fi
        done <<< "$DISKS"
        
        # Если не нашли SSD/NVMe, берем первый HDD
        if [[ -z "$RECOMMENDED_DISK" ]]; then
            FIRST_DISK=$(echo "$DISKS" | head -1 | awk '{print $1}')
            RECOMMENDED_DISK="/dev/$FIRST_DISK"
            DISK_TYPE="hdd"
            log "Обнаружен HDD диск: $FIRST_DISK"
        fi
        
        log "Рекомендуемый диск для установки: $RECOMMENDED_DISK ($DISK_TYPE)"
    else
        warn "Не могу определить диски"
        RECOMMENDED_DISK="/dev/sda"
        DISK_TYPE="unknown"
    fi
}

# ==============================================================================
# ГЕНЕРАЦИЯ КОНФИГУРАЦИИ
# ==============================================================================

select_template() {
    info "🎯 Выбор шаблона конфигурации..."
    
    # Определяем шаблон на основе железа
    if [[ "$GPU_TYPE" == "nvidia" && "$GPU_HYBRID" == "true" ]]; then
        TEMPLATE="nvidia-hybrid"
        log "Выбран шаблон: NVIDIA Optimus/Prime"
        
    elif [[ "$CPU_TYPE" == "intel" && "$DEVICE_TYPE" == "laptop" ]]; then
        TEMPLATE="intel-laptop"
        log "Выбран шаблон: Intel ноутбук"
        
    elif [[ "$CPU_TYPE" == "amd" && "$DEVICE_TYPE" == "desktop" ]]; then
        TEMPLATE="amd-desktop"
        log "Выбран шаблон: AMD ПК"
        
    elif [[ "$CPU_TYPE" == "intel" && "$DEVICE_TYPE" == "desktop" ]]; then
        TEMPLATE="intel-desktop"
        log "Выбран шаблон: Intel ПК"
        
    elif [[ "$CPU_TYPE" == "amd" && "$DEVICE_TYPE" == "laptop" ]]; then
        TEMPLATE="amd-laptop"
        log "Выбран шаблон: AMD ноутбук"
        
    else
        TEMPLATE="generic"
        warn "Выбран общий шаблон (не удалось определить железо)"
    fi
}

generate_recommendations() {
    echo ""
    echo -e "${MAGENTA}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${MAGENTA}                     РЕКОМЕНДАЦИИ                               ${NC}"
    echo -e "${MAGENTA}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    echo -e "${WHITE}🎯 Основная конфигурация:${NC}"
    echo "  • Шаблон: $TEMPLATE"
    echo "  • Имя хоста: $(hostname 2>/dev/null || echo "nixos-hyprland")"
    
    if [[ "$HIDPI_SCALE" != "1.0" ]]; then
        echo -e "${WHITE}🖥️ HiDPI настройки:${NC}"
        echo "  • Масштаб интерфейса: $HIDPI_SCALE"
        echo "  • DPI: $(echo "$HIDPI_SCALE * 96" | bc | cut -d. -f1)"
    fi
    
    if [[ "$IS_OLED" == "true" ]]; then
        echo -e "${WHITE}🖤 OLED экран:${NC}"
        echo "  • Включить защиту от выгорания"
        echo "  • Использовать тёмные темы"
        echo "  • Включить автоматическую блокировку экрана"
    fi
    
    if [[ "$DEVICE_TYPE" == "laptop" ]]; then
        echo -e "${WHITE}🔋 Ноутбук:${NC}"
        echo "  • Включить управление питанием (TLP)"
        echo "  • Настроить пороги заряда батареи"
        echo "  • Оптимизировать для энергосбережения"
    fi
    
    if [[ "$GPU_TYPE" == "nvidia" ]]; then
        echo -e "${WHITE}🎮 NVIDIA графика:${NC}"
        echo "  • Использовать драйверы NVIDIA"
        if [[ "$GPU_HYBRID" == "true" ]]; then
            echo "  • Включить режим Prime/Optimus"
        fi
    fi
    
    echo ""
    echo -e "${WHITE}💾 Установка на диск:${NC}"
    echo "  • Диск: $RECOMMENDED_DISK ($DISK_TYPE)"
    echo "  • Тип таблицы разделов: GPT"
    echo "  • Файловая система: ext4"
    
    echo ""
    echo -e "${WHITE}🚀 Дальнейшие действия:${NC}"
    echo "  1. Проверить вывод выше"
    echo "  2. Запустить установку: sudo ./install.sh"
    echo "  3. Или сгенерировать конфиг: sudo ./install.sh --generate"
    echo ""
}

# ==============================================================================
# ГЛАВНАЯ ФУНКЦИЯ
# ==============================================================================

show_info_only() {
    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}             АНАЛИЗ СИСТЕМЫ ДЛЯ NIXOS + HYPRLAND                ${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    detect_cpu
    echo ""
    
    detect_gpu
    echo ""
    
    detect_device_type
    echo ""
    
    detect_display
    echo ""
    
    detect_memory
    echo ""
    
    detect_disks
    echo ""
    
    select_template
    echo ""
    
    generate_recommendations
}

generate_config() {
    local HOST_NAME="${1:-honor}"
    
    info "📝 Генерация конфигурации для хоста: $HOST_NAME"
    
    # Проверяем существование шаблона
    if [[ ! -f "hosts/templates/${TEMPLATE}.nix" ]]; then
        error "Шаблон $TEMPLATE не найден!"
    fi
    
    # Создаем директорию для хоста
    mkdir -p "hosts/$HOST_NAME"
    
    # Копируем и адаптируем шаблон
    cp "hosts/templates/${TEMPLATE}.nix" "hosts/$HOST_NAME/default.nix"
    
    # Заменяем плейсхолдеры (если есть)
    if grep -q "{{HIDPI_SCALE}}" "hosts/$HOST_NAME/default.nix"; then
        sed -i "s/{{HIDPI_SCALE}}/$HIDPI_SCALE/g" "hosts/$HOST_NAME/default.nix"
    fi
    
    if grep -q "{{IS_OLED}}" "hosts/$HOST_NAME/default.nix"; then
        sed -i "s/{{IS_OLED}}/$IS_OLED/g" "hosts/$HOST_NAME/default.nix"
    fi
    
    if grep -q "{{CPU_CORES}}" "hosts/$HOST_NAME/default.nix"; then
        sed -i "s/{{CPU_CORES}}/$CPU_CORES/g" "hosts/$HOST_NAME/default.nix"
    fi
    
    log "Конфигурация создана: hosts/$HOST_NAME/default.nix"
    
    # Обновляем flake.nix
    update_flake "$HOST_NAME"
}

update_flake() {
    local HOST_NAME="$1"
    
    info "🔄 Обновление flake.nix для хоста: $HOST_NAME"
    
    # Создаем временный файл
    cat > flake.nix.tmp << 'EOF'
{
  description = "NixOS + Hyprland для {{HOST_NAME}}";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    home-manager.url = "github:nix-community/home-manager";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
  };

  nixConfig = {
    extra-substituters = [ "https://hyprland.cachix.org" ];
    extra-trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
  };

  outputs = { self, nixpkgs, hyprland, home-manager, nixos-hardware, ... }@inputs:
    let
      system = "x86_64-linux";
      username = "user";
      
      specialArgs = { inherit inputs username; };

      mkSystem = hostname: extraModules: nixpkgs.lib.nixosSystem {
        inherit system specialArgs;
        modules = [
          ./hosts/common/configuration.nix
          (./hosts + "/${hostname}")
          hyprland.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = specialArgs;
            home-manager.users.${username} = import ./home/common.nix;
          }
        ] ++ extraModules;
      };
    in
    {
      nixosConfigurations = {
        {{HOST_NAME}} = mkSystem "{{HOST_NAME}}" [
          ./modules/base/core-packages.nix
          ./modules/base/fonts.nix
          ./modules/base/security.nix
          ./modules/desktop/hyprland.nix
          ./modules/desktop/wayland-utils.nix
          {{HARDWARE_MODULES}}
        ];
      };
    };
}
EOF

    # Генерируем строку аппаратных модулей
    local HARDWARE_MODULES=""
    
    if [[ "$GPU_TYPE" == "nvidia" ]]; then
        HARDWARE_MODULES="$HARDWARE_MODULES\n        ./modules/hardware/nvidia.nix"
    fi
    
    if [[ "$CPU_TYPE" == "intel" ]]; then
        HARDWARE_MODULES="$HARDWARE_MODULES\n        ./modules/hardware/intel.nix"
    elif [[ "$CPU_TYPE" == "amd" ]]; then
        HARDWARE_MODULES="$HARDWARE_MODULES\n        ./modules/hardware/amd.nix"
    fi
    
    if [[ "$IS_OLED" == "true" ]]; then
        HARDWARE_MODULES="$HARDWARE_MODULES\n        ./modules/hardware/oled.nix"
    fi
    
    if [[ "$DEVICE_TYPE" == "laptop" ]]; then
        HARDWARE_MODULES="$HARDWARE_MODULES\n        nixos-hardware.nixosModules.common-pc-laptop"
    fi
    
    # Заменяем плейсхолдеры
    sed -i "s/{{HOST_NAME}}/$HOST_NAME/g" flake.nix.tmp
    sed -i "s|{{HARDWARE_MODULES}}|$HARDWARE_MODULES|g" flake.nix.tmp
    
    # Заменяем оригинальный файл
    mv flake.nix.tmp flake.nix
    
    log "Flake конфигурация обновлена"
    log "Для установки выполните: sudo nixos-install --flake .#$HOST_NAME"
}

# ==============================================================================
# CLI ИНТЕРФЕЙС
# ==============================================================================

show_help() {
    echo -e "${GREEN}Умный детектор железа для NixOS + Hyprland${NC}"
    echo ""
    echo "Использование: $0 [опции]"
    echo ""
    echo "Опции:"
    echo "  --info-only, -i     Показать информацию о системе"
    echo "  --generate, -g      Сгенерировать конфигурацию"
    echo "  --host=NAME         Имя хоста для конфигурации"
    echo "  --help, -h          Показать эту справку"
    echo ""
    echo "Примеры:"
    echo "  $0 --info-only                     # Показать анализ системы"
    echo "  sudo $0 --generate my-laptop       # Сгенерировать конфиг"
    echo ""
    echo "Автоматическое определение:"
    echo "  CPU, GPU, тип устройства, HiDPI, OLED, память, диски"
    exit 0
}

main() {
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║    УМНЫЙ ДЕТЕКТОР ЖЕЛЕЗА ДЛЯ NIXOS + HYPRLAND 2026             ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Парсим аргументы
    local MODE="info"
    local HOST_NAME="honor"
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --info-only|-i)
                MODE="info"
                shift
                ;;
            --generate|-g)
                MODE="generate"
                if [[ -n "$2" && ! "$2" =~ ^- ]]; then
                    HOST_NAME="$2"
                    shift
                fi
                shift
                ;;
            --host=*)
                HOST_NAME="${1#*=}"
                shift
                ;;
            --help|-h)
                show_help
                ;;
            *)
                error "Неизвестный аргумент: $1"
                ;;
        esac
    done
    
    # Проверяем права для генерации
    if [[ "$MODE" == "generate" && $EUID -ne 0 ]]; then
        error "Для генерации конфигурации нужны права root!"
    fi
    
    # Выполняем анализ
    if [[ "$MODE" == "info" ]]; then
        show_info_only
    elif [[ "$MODE" == "generate" ]]; then
        # Сначала анализируем
        detect_cpu
        detect_gpu
        detect_device_type
        detect_display
        detect_memory
        detect_disks
        select_template
        
        # Потом генерируем
        generate_config "$HOST_NAME"
        
        echo ""
        echo -e "${GREEN}✅ Конфигурация успешно сгенерирована!${NC}"
        echo ""
        echo "Что дальше:"
        echo "  1. Проверьте сгенерированные файлы:"
        echo "     - hosts/$HOST_NAME/default.nix"
        echo "     - flake.nix"
        echo "  2. При необходимости отредактируйте их"
        echo "  3. Запустите установку: sudo ./install.sh"
        echo ""
    fi
}

# Запускаем главную функцию
main "$@"