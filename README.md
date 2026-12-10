# Arch Hyprland + Quickshell Dotfiles (Omarchy-based)

Чистая, модульная конфигурация (dotfiles + идемпотентный установщик) поверх **стандартного Arch Linux**, построенная на базе визуальной оболочки **Quickshell**, **Hyprland (Lua)**, системы тем и инструментов для ИИ-агентов из проекта Omarchy — **без ребрендинга ОС** и **без дистрибутивного bloat-софта**.

- **Система:** оригинальный Arch Linux (`/etc/os-release` не изменяется, `fastfetch` показывает стандартный логотип и имя Arch Linux).
- **Графика и WM:** `hyprland` + `quickshell` + `uwsm` + `greetd` (`tuigreet`).
- **Стек по умолчанию:** терминал `foot` (конфиги для `alacritty`, `ghostty`, `kitty` также сохранены), браузер `firefox`, файловые менеджеры `nautilus` и `yazi`, редактор `neovim`.
- **Темы и кастомизация:** все темы (`themes/`) и быстрая синхронизация цветов между оболочкой, терминалом, `btop`, `tmux`, GTK/Qt (`qtengine`).
- **ИИ-агенты:** `mise`, `uv`, `nodejs`, `opencode`, `omarchy-agent` и навыки из `default/agents/`.
- **VM и реальное железо:** автоопределение виртуальных машин (VirtualBox / QEMU / KVM) и `llvmpipe` — в VM автоматически отключаются анимации и включаются программные курсоры (`cursor.no_hardware_cursors = true`), а на реальном железе сохраняется полная производительность.

---

## Шаг 1. Настройка `archinstall`

Загрузитесь с официального ISO Arch Linux, подключите сеть (`iwctl` для Wi-Fi или кабель) и запустите `archinstall`. Выберите следующие параметры:

1. **Profile:** `Type` -> **`Minimal`** (без предустановленного DE/WM и графических драйверов).
2. **Audio:** **`PipeWire`** (рекомендуется; при необходимости установщик также донастроит сервисы).
3. **Network configuration:** **`Use NetworkManager`** (обязательно для работы сетевого апплета и Wi-Fi сразу после загрузки).
4. **User account:** создайте обычного пользователя и отметьте **`Should be a superuser (sudo)` = Yes** (установщик запрещает запуск от `root`).
5. **Additional packages:** добавьте **`git`** (при желании `nano` или `vim`).
6. **Bootloader / Disk:** стандартные для вашей системы (`systemd-boot` или `grub`).

Завершите установку и перезагрузитесь в свежеустановленную систему.

---

## Шаг 2. Развёртывание после первой загрузки

Войдите под своим пользователем в консоли (TTY) и выполните 3 команды:

```bash
git clone <URL_ВАШЕГО_РЕПОЗИТОРИЯ> ~/.local/share/omarchy
cd ~/.local/share/omarchy
chmod +x install.sh scripts/*.sh && ./install.sh
```

После завершения установки перезагрузите систему:

```bash
sudo reboot
```

Откроется экран входа `tuigreet`, который запустит Hyprland через `uwsm`.

---

## Опции `install.sh` и структура

```text
install.sh                   # Главная идемпотентная точка входа
install/
├── packages-official.txt    # Очищенный список пакетов из core/extra
└── packages-aur.txt         # Пакеты из AUR (qtengine)
scripts/
├── 01-preflight.sh          # Проверка Arch Linux, обычного пользователя и sudo
├── 02-aur-helper.sh         # pacman -Syu, base-devel, git, автоустановка yay/paru
├── 03-drivers.sh            # mesa, vulkan, микрокод и GPU-драйверы (VM + железо)
├── 04-packages.sh           # Установка официальных и AUR-пакетов
├── 05-services.sh           # NetworkManager, bluetooth, pipewire, greetd + tuigreet
└── 06-dotfiles.sh           # Раскладка конфигов (с бэкапами), шрифты, MIME, темы, AI-навыки
```

Дополнительные флаги:
- `./install.sh --aur-helper paru` — установить `paru` вместо `yay` (если ни один AUR-хелпер ещё не установлен).
- `./install.sh --skip-aur` — пропустить установку пакетов из AUR.
- `./install.sh --copy` — скопировать конфиги в `~/.config` вместо создания симлинков (по умолчанию статичные конфиги линкуются, а изменяемые — копируются при отсутствии; существующие файлы предварительно сохраняются с суффиксом `.bak.<timestamp>`).

---

## Основные горячие клавиши

- `Super + Return` — терминал (`foot`)
- `Super + Shift + B` — браузер (`firefox`)
- `Super + Shift + F` — файловый менеджер (`nautilus`)
- `Super + Shift + E` — терминальный файловый менеджер (`yazi`)
- `Super + Shift + N` — редактор (`neovim`)
- `Super + Space` — главное меню / запуск приложений
- `Super + Ctrl + T` — переключение темы
- `Super + Ctrl + W` — смена обоев
- `Super + Shift + Ctrl + A` — запуск / выбор ИИ-агента
- `Super + K` — список всех горячих клавиш
