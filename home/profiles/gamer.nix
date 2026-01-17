{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    # Игровые клиенты
    steam
    heroic         # Epic Games, GOG
    lutris         # Менеджер игр
    bottles        # Wine менеджер
    
    # Wine и совместимость
    wineWowPackages.staging
    winetricks
    protontricks
    
    # Эмуляторы
    dolphin-emu    # GameCube/Wii
    pcsx2          # PlayStation 2
    rpcs3          # PlayStation 3
    yuzu           # Nintendo Switch
    citra          # Nintendo 3DS
    m64p           # Nintendo 64
    duckstation    # PlayStation 1
    
    # Retro gaming
    retroarch      # Мультисистемный эмулятор
    libretro.core
    
    # Утилиты производительности
    mangohud       # Overlay статистики
    goverlay       # GUI для mangohud
    vkBasalt       # ReShade для Vulkan
    gamescope      # Wayland compositor для игр
    
    # Контроллеры
    sc-controller  # Steam Controller
    antimicrox     # Маппинг контроллеров
    
    # Голосовой чат
    mumble
    teamspeak_client
    
    # Утилиты
    gamemode       # Оптимизация системы для игр
    goverlay-layer # Overlay менеджер
    piper          # Настройка мышей
    
    # Игры с открытым исходным кодом
    superTuxKart
    minetest
    xonotic
    openspades
    teeworlds
    
    # Платформеры
    celeste
    shovel-knight-dig
    
    # Шахматы
    stockfish
    lichess
  ];
}