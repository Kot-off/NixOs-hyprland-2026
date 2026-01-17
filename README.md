```markdown
# 🚀 NixOS + Hyprland — Умная сборка 2026

Современная, лёгкая и производительная сборка NixOS с оконным менеджером Hyprland. Автоматически адаптируется под ваше железо (Intel/AMD/NVIDIA, ноутбук/десктоп, HiDPI).

> **Актуально на**: Январь 2026  
> **Версия NixOS**: 24.11 (или новее)  
> **Требования**: UEFI система, минимум 50GB SSD, интернет

---

## ✨ Особенности

### 🎯 Автоматизация
- **🤖 Автодетект железа** — скрипт сам определит CPU/GPU, тип устройства, HiDPI
- **🚀 Одно-командная установка** — `sudo ./install.sh --auto`
- **🎨 Адаптивные шаблоны** — под Intel/AMD/NVIDIA, ноутбук/десктоп

### 💻 Современный стек
- **🖼️ Hyprland 2026** — Wayland композитор с UWSM
- **🔧 Nix Flakes** — воспроизводимые сборки
- **🎮 Оптимизации** — для игр, OLED, энергосбережения

### ⚙️ DevOps готовность
- **🐳 Docker & Podman** — контейнеризация из коробки
- **☸️ Kubernetes** — kubectl, k9s, helm, minikube
- **🏗️ Infrastructure as Code** — Terraform, Ansible, Pulumi
- **🔒 Безопасность** — LUKS шифрование, firewall, без пароля root

---

## 📋 Предварительные требования

### 1. Подготовка LiveCD
```bash
# Скачать минимальный образ NixOS
wget https://channels.nixos.org/nixos-unstable/latest-nixos-minimal-x86_64-linux.iso

# Запись на USB (Linux)
sudo dd if=latest-nixos-minimal-x86_64-linux.iso of=/dev/sdX bs=4M status=progress && sync

# Windows/macOS: используйте BalenaEtcher или Rufus
```

### 2. Настройка BIOS/UEFI
- Включите UEFI mode (отключите Legacy/CSM)
- Отключите Secure Boot
- Установите загрузку с USB на первое место
- Для ноутбуков: включите VT-x/AMD-V для виртуализации

---

## 🚀 Быстрая установка

### Вариант A: Полностью автоматическая (рекомендуется)
```bash
# Из LiveCD NixOS
sudo -i
git clone https://github.com/ваш-юзер/nixos-hyprland-2026.git
cd nixos-hyprland-2026
sudo ./install.sh --auto
```

### Вариант B: С шифрованием диска
```bash
sudo ./install.sh --encrypt --host=my-laptop --user=alex
```

### Вариант C: Ручная настройка
```bash
# 1. Определить железо
./hardware-detector.sh --info-only

# 2. Интерактивная установка
sudo ./install.sh

# 3. Следуйте подсказкам
```

---

## 🔧 Параметры установки

**Основные параметры:**
```bash
--auto                    # Автоматический режим (все по умолчанию)
--encrypt                 # Включить LUKS шифрование диска
--drive=/dev/nvme0n1      # Указать конкретный диск
--host=my-pc              # Имя хоста (по умолчанию: nixos-hyprland)
--user=username           # Имя пользователя (по умолчанию: user)
```

**Примеры использования:**
```bash
# Для ноутбука с шифрованием
sudo ./install.sh --encrypt --host=laptop --user=alex

# Для десктопа с быстрым NVMe
sudo ./install.sh --drive=/dev/nvme0n1 --host=desktop

# Полная автоматика
sudo ./install.sh --auto
```

---

## 📁 Структура проекта
```
nixos-hyprland-2026/
├── flake.nix                    # Основная конфигурация Flake
├── hardware-detector.sh         # Определитель железа (300+ строк)
├── install.sh                   # Установщик (250+ строк)
├── hosts/                       # Конфигурации хостов
│   ├── common/                  # Общие настройки
│   └── templates/               # Шаблоны под разное железо
├── modules/                     # Модули конфигурации
│   ├── base/                    # Базовые пакеты и настройки
│   ├── desktop/                 # Hyprland и Wayland
│   ├── hardware/                # Оптимизации под CPU/GPU
│   └── optional/                # Игры, виртуализация
├── home/                        # Пользовательские настройки
│   ├── common.nix               # Общие user настройки
│   ├── profiles/                # Профили: developer/designer/gamer
│   └── hyprland.nix             # Конфиг Hyprland для home-manager
└── dotfiles/                    # Примеры конфигов (.config)
```

---

## 🎮 Горячие клавиши Hyprland

### Основные комбинации
| Клавиши | Действие | Описание |
|---------|----------|----------|
| `Super + Enter` | Терминал | Открыть Kitty |
| `Super + D` | Лаунчер | Rofi application launcher |
| `Super + Q` | Закрыть окно | Kill active window |
| `Super + F` | Полный экран | Toggle fullscreen |
| `Super + V` | Плавающее окно | Toggle floating |
| `Super + P` | Меню питания | Power menu (logout/reboot/shutdown) |

### Управление окнами
| Клавиши | Действие |
|---------|----------|
| `Super + ←/→/↑/↓` | Переместить фокус |
| `Super + Shift + ←/→/↑/↓` | Переместить окно |
| `Super + 1-9` | Переключить рабочий стол |
| `Super + Shift + 1-9` | Переместить окно на рабочий стол |

### Рабочие столы и мультимедиа
| Клавиши | Действие |
|---------|----------|
| `Super + S` | Специальный рабочий стол |
| `Super + Tab` | Переключить последнее окно |
| `Print` | Скриншот области |
| `Shift + Print` | Скриншот всего экрана |
| `XF86AudioPlay` | Play/Pause музыки |
| `XF86AudioNext/Prev` | Следующий/предыдущий трек |
| `XF86AudioRaise/Lower` | Громкость +/- |
| `XF86MonBrightnessUp/Down` | Яркость +/- |

### Дополнительные комбинации
- `Super + L` — Заблокировать экран (swaylock)
- `Super + Shift + R` — Перезагрузить конфиг Hyprland
- `Super + Shift + E` — Выйти из сессии
- `Super + J` — Переключить split layout
- `Super + Space` — Изменить раскладку (us/ru)

---

## 🐛 Решение проблем

### 1. Не загружается графическая среда
```bash
# Переключиться на TTY: Ctrl+Alt+F2
# Проверить службу дисплея
sudo systemctl status display-manager

# Просмотреть логи
journalctl -u display-manager -b -f

# Временное отключение Hyprland
sudo systemctl disable display-manager
sudo nixos-rebuild boot
```

### 2. Проблемы с NVIDIA драйверами
```bash
# Временно переключиться на nouveau
sudo nixos-rebuild switch --option nixpkgs.config.allowUnfree=false

# Проверить состояние драйверов
nvidia-smi
lsmod | grep nvidia

# Если есть проблемы с Wayland:
# Временно использовать X11 в конфигурации
services.xserver.displayManager.gdm.wayland = false;
```

### 3. Нет звука
```bash
# Проверить PipeWire
systemctl --user status pipewire pipewire-pulse wireplumber

# Перезапустить звуковой стек
systemctl --user restart pipewire pipewire-pulse

# Проверить устройства
pactl list sinks
wpctl status

# Установить устройство по умолчанию
wpctl set-default <ID>
```

### 4. Проблемы с Wi-Fi/сетью
```bash
# Перезапустить NetworkManager
sudo systemctl restart NetworkManager

# Проверить соединение
nmcli device status
nmcli connection show

# Сканировать сети
nmcli device wifi list
```

### 5. Сломанная конфигурация Nix
```bash
# Откатиться на предыдущую сборку
sudo nixos-rebuild switch --rollback

# Загрузить другую поколение из GRUB
# Выберите старую версию в меню загрузки

# Экстренное восстановление
# Загрузитесь с LiveCD и смонтируйте раздел:
sudo mount /dev/your-root-partition /mnt
sudo nixos-rebuild switch --flake /mnt/etc/nixos#your-host
```

### 6. Мало места на диске
```bash
# Очистить кэш Nix
sudo nix-collect-garbage -d
sudo nix-store --optimise

# Удалить старые поколения
sudo nix-collect-garbage --delete-older-than 7d

# Показать использование
nix-store --query --requisites /run/current-system | du -h -c -t 100M
```

---

## 🔄 Обновление системы

### Ежедневное обновление:
```bash
# Обновить флейк (пакеты и конфигурацию)
sudo nix flake update
sudo nixos-rebuild switch --flake .#your-host

# Только обновить пакеты
sudo nixos-rebuild switch --upgrade

# Пересобрать с новыми опциями
sudo nixos-rebuild switch --flake .#your-host --option substituters "https://cache.nixos.org https://hyprland.cachix.org"
```

### Обновить конкретный пакет:
```bash
# Найти последнюю версию
nix search nixpkgs package-name

# Обновить в конфигурации:
# 1. Отредактировать flake.nix или соответствующий модуль
# 2. Или использовать unstable канал
```

---

## ⚙️ Настройка под себя

### 1. Изменить имя пользователя:
```bash
# В файле flake.nix заменить
username = "user" → username = "ваше-имя"

# Пересобрать
sudo nixos-rebuild switch --flake .#your-host
```

### 2. Добавить свои пакеты:
```nix
# В home/profiles/developer.nix
home.packages = with pkgs; [
  ваш-пакет-1
  ваш-пакет-2
];
```

### 3. Настройка Hyprland:
```bash
# Основной конфиг: home/hyprland.nix
# Или dotfiles/hypr/hyprland.conf для быстрого старта

# После изменений:
home-manager switch
```

### 4. Добавить свой модуль:
```nix
# Создать modules/optional/my-module.nix
{ config, pkgs, ... }:
{
  # ваша конфигурация
}

# Добавить в flake.nix
modules = [
  ./modules/optional/my-module.nix
];
```

---

## 📊 Мониторинг и оптимизация

### Производительность системы:
```bash
# Показать использование ресурсов
btop
htop
nvitop  # для NVIDIA

# Проверить температуру
sensors
watch -n 1 'cat /sys/class/thermal/thermal_zone*/temp'

# Мониторинг дисков
iotop
iostat -x 1

# Сеть
iftop
nethogs
```

### Для ноутбуков:
```bash
# Состояние батареи
upower -i /org/freedesktop/UPower/devices/battery_BAT0
cat /sys/class/power_supply/BAT0/capacity

# Управление энергией
sudo powertop --auto-tune
tlp-stat

# Фанаты
sensors | grep fan
```

### Анализ загрузки:
```bash
# Время загрузки
systemd-analyze
systemd-analyze critical-chain
systemd-analyze plot > boot.svg

# Медленные службы
systemd-analyze blame
```

---

## 🤝 FAQ

**Q: Как изменить раскладку клавиатуры?**  
A: В home/hyprland.nix в секции input:
```nix
input = {
  kb_layout = "us,ru";
  kb_options = "grp:alt_shift_toggle";
};
```

**Q: Как добавить второй монитор?**  
A: В конфиге Hyprland:
```ini
monitor=DP-1,2560x1440@144,0x0,1
monitor=HDMI-A-1,1920x1080@60,2560x0,1
```

**Q: Steam игры не запускаются?**  
A: Убедитесь что включены 32-bit библиотеки:
```bash
# В modules/optional/gaming.nix должно быть:
hardware.opengl.driSupport32Bit = true;
hardware.pulseaudio.support32Bit = true;
```

**Q: Нет Bluetooth?**  
A: Проверьте:
```bash
sudo systemctl enable bluetooth
sudo systemctl start bluetooth
bluetoothctl
```

**Q: Как включить ZRAM?**  
A: Добавьте в конфигурацию:
```nix
zramSwap.enable = true;
zramSwap.memoryPercent = 50;
```

**Q: Как бэкапить конфигурацию?**  
A: Вся конфигурация уже в Git. Для бэкапа данных:
```bash
# Установить restic
nix-shell -p restic

# Инициализировать репозиторий
restic init -r /path/to/backup

# Бэкап домашней директории
restic backup -r /path/to/backup ~/
```

---

## 🎨 Кастомизация

### Темы:
```bash
# GTK темы
nix-shell -p arc-theme papirus-icon-theme

# QT темы
nix-shell -p qt5ct qt6ct

# Установить в конфигурации:
qt.style = "adwaita-dark";
gtk.theme.name = "Adwaita-dark";
```

### Обои:
```bash
# Использовать swww
swww init
swww img ~/Pictures/wallpaper.jpg --transition-type wipe

# Автоматическая смена
while true; do
  swww img $(find ~/Pictures/wallpapers -type f | shuf -n 1)
  sleep 300
done
```

### Шрифты:
```bash
# Установить дополнительные шрифты
nix-shell -p nerdfonts

# В конфигурации:
fonts.packages = with pkgs; [
  (nerdfonts.override { fonts = [ "FiraCode" "JetBrainsMono" ]; })
];
```

---

## 📞 Поддержка

### Сообщества:
- NixOS RU Telegram: @nixos_ru
- NixOS Discourse: discourse.nixos.org
- Hyprland Discord: discord.gg/hyprland

### Полезные ресурсы:
- [NixOS Wiki](https://nixos.wiki)
- [Hyprland Wiki](https://wiki.hyprland.org)
- [Home Manager Manual](https://nix-community.github.io/home-manager)

### Багрепорты:
- GitHub Issues: Issues
- Перед созданием issue проверьте открытые issues и FAQ

---

## 📄 Лицензия
MIT License - смотрите файл LICENSE

---

## 🙏 Благодарности
- Команда NixOS за удивительную систему
- Сообщество Hyprland за лучший Wayland композитор
- Всем контрибьюторам open-source проектов
- NixOS RU сообществу за помощь и поддержку

---

## 🔮 Планы развития
- Поддержка Secure Boot
- Btrfs + автоматические снапшоты
- NixOS тесты (vm-test)
- Улучшенная поддержка сенсорных экранов
- Мобильная версия (для планшетов)

