{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    # Графические редакторы
    gimp            # Растровая графика
    inkscape        # Векторная графика
    krita           # Цифровая живопись
    darktable       # Обработка RAW
    rawtherapee     # Альтернатива darktable
    
    # 3D и анимация
    blender         # 3D моделирование и анимация
    freecad         # Параметрическое 3D CAD
    openscad        # Программируемое CAD
    
    # Вектор и дизайн
    figma-linux     # UI/UX дизайн
    pencil2d        # 2D анимация
    synfigstudio    # Профессиональная 2D анимация
    
    # Видео и аудио
    kdenlive        # Видеомонтаж
    obs-studio      # Запись и стриминг
    audacity        # Аудио редактор
    
    # Прототипирование
    pencil-project  # Прототипирование интерфейсов
    
    # Цвета и палитры
    gpick           # Пипетка и менеджер цветов
    palettegen      # Генератор палитр
    
    # Фонты
    fontforge       # Редактор шрифтов
    birdfont        # Создание шрифтов
    
    # PDF и документы
    scribus         # Верстка и издательство
    pdfarranger     # Управление PDF
    
    # Скриншоты и запись
    flameshot       # Скриншоты с аннотациями
    peek            # Запись GIF
    simplescreenrecorder
    
    # Утилиты
    imagemagick     # Конвертация изображений
    exiftool        # Метаданные
    xournalpp       # Аннотации PDF
  ];
}