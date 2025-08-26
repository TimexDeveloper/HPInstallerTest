#!/bin/bash

# ==================== КОНФИГУРАЦИЯ ====================
USERNAME=$(whoami)
HYPRLAND_DIR="$HOME/.config/hypr"
WAYBAR_DIR="$HOME/.config/waybar"
ROFI_DIR="$HOME/.config/rofi"

# ==================== ФУНКЦИИ ====================
print_status() {
    echo -e "\n\033[1;34m==> \033[1;37m$1\033[0m"
}

print_success() {
    echo -e "\033[1;32m✓ $1\033[0m"
}

print_error() {
    echo -e "\033[1;31m✗ $1\033[0m"
}

install_package() {
    sudo pacman -S --needed --noconfirm "$1"
}

# ==================== ПРОВЕРКА ROOT ====================
if [ "$(id -u)" -eq 0 ]; then
    print_error "Не запускайте скрипт от root!"
    exit 1
fi

# ==================== ОБНОВЛЕНИЕ СИСТЕМЫ ====================
print_status "Обновление системы..."
sudo pacman -Syu --noconfirm

# ==================== УСТАНОВКА HYPRLAND И ЗАВИСИМОСТЕЙ ====================
print_status "Установка Hyprland и зависимостей..."

# Основные пакеты
install_package hyprland
install_package waybar
install_package rofi
install_package kitty
install_package swaybg
install_package swayidle
install_package swaylock-effects
install_package wl-clipboard
install_package mako
install_package grim
install_package slurp
install_package wf-recorder
install_package wlogout

# Звук
install_package pipewire
install_package pipewire-pulse
install_package pipewire-alsa
install_package pipewire-jack
install_package wireplumber
install_package pavucontrol

# Шрифты
install_package ttf-jetbrains-mono-nerd
install_package noto-fonts
install_package noto-fonts-cjk
install_package noto-fonts-emoji

# Утилиты
install_package polkit-kde-agent
install_package networkmanager
install_package network-manager-applet
install_package bluez
install_package bluez-utils
install_package blueman
install_package brightnessctl
install_package gvfs
install_package thunar
install_package tumbler
install_package xdg-user-dirs
install_package xdg-utils

# ==================== НАСТРОЙКА СЕРВИСОВ ====================
print_status "Настройка сервисов..."

# Включаем звуковые сервисы
systemctl --user enable pipewire pipewire-pulse wireplumber
systemctl --user start pipewire pipewire-pulse wireplumber

# Включаем Bluetooth
sudo systemctl enable bluetooth
sudo systemctl start bluetooth

# Включаем NetworkManager
sudo systemctl enable NetworkManager
sudo systemctl start NetworkManager

# ==================== СОЗДАНИЕ КОНФИГОВ ====================
print_status "Создание конфигурационных файлов..."

# Создаём директории
mkdir -p "$HYPRLAND_DIR" "$WAYBAR_DIR" "$ROFI_DIR" "$HYPRLAND_DIR/scripts" "$WAYBAR_DIR/scripts"

# ==================== HYPRLAND CONFIG ====================
cat > "$HYPRLAND_DIR/hyprland.conf" << 'EOF'
# ==================== АВТОЗАПУСК ====================
exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
exec-once = systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
exec-once = ~/.config/hypr/scripts/wallpaper.sh
exec-once = waybar
exec-once = mako
exec-once = swayidle
exec-once = nm-applet --indicator
exec-once = /usr/lib/polkit-kde-authentication-agent-1
exec-once = wl-paste --type text --watch cliphist store
exec-once = wl-paste --type image --watch cliphist store
exec-once = wireplumber

# ==================== ПЕРЕМЕННЫЕ СРЕДЫ ====================
env = XCURSOR_SIZE,24
env = QT_QPA_PLATFORM,wayland
env = QT_WAYLAND_DISABLE_WINDOWDECORATION,1
env = GDK_BACKEND,wayland
env = SDL_VIDEODRIVER,wayland
env = CLUTTER_BACKEND,wayland
env = MOZ_ENABLE_WAYLAND,1

# ==================== МОНИТОР ====================
monitor=,preferred,auto,1

# ==================== АВТОЛОГИН ====================
exec-once = dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

# ==================== ИНПУТ ====================
input {
    kb_layout = us,ru
    kb_options = grp:win_space_toggle
    follow_mouse = 1
    touchpad {
        natural_scroll = yes
    }
}

# ==================== ОБЩИЕ НАСТРОЙКИ ====================
general {
    gaps_in = 5
    gaps_out = 10
    border_size = 2
    col.active_border = rgba(33ccffee) rgba(00ff99ee) 45deg
    col.inactive_border = rgba(595959aa)
    layout = dwindle
}

# ==================== ДЕКОРАЦИИ ====================
decoration {
    rounding = 10
    blur {
        enabled = true
        size = 3
        passes = 1
    }
    drop_shadow = yes
    shadow_range = 4
    shadow_render_power = 3
    col.shadow = rgba(1a1a1aee)
}

# ==================== АНИМАЦИИ ====================
animations {
    enabled = yes
    bezier = myBezier, 0.05, 0.9, 0.1, 1.05
    animation = windows, 1, 7, myBezier
    animation = windowsOut, 1, 7, default, popin 80%
    animation = border, 1, 10, default
    animation = borderangle, 1, 8, default
    animation = fade, 1, 7, default
    animation = workspaces, 1, 6, default
}

# ==================== LAYOUT ====================
dwindle {
    pseudotile = yes
    preserve_split = yes
}

master {
    new_is_master = true
}

# ==================== ГESTURES ====================
gestures {
    workspace_swipe = on
}

# ==================== БИНДЫ ====================
$mainMod = SUPER

bind = $mainMod, Q, exec, kitty
bind = $mainMod, C, killactive,
bind = $mainMod, M, exit,
bind = $mainMod, E, exec, thunar
bind = $mainMod, V, togglefloating,
bind = $mainMod, R, exec, rofi -show drun
bind = $mainMod, P, pseudo,
bind = $mainMod, J, togglesplit,

bind = $mainMod, left, movefocus, l
bind = $mainMod, right, movefocus, r
bind = $mainMod, up, movefocus, u
bind = $mainMod, down, movefocus, d

bind = $mainMod, 1, workspace, 1
bind = $mainMod, 2, workspace, 2
bind = $mainMod, 3, workspace, 3
bind = $mainMod, 4, workspace, 4
bind = $mainMod, 5, workspace, 5

bind = $mainMod SHIFT, 1, movetoworkspace, 1
bind = $mainMod SHIFT, 2, movetoworkspace, 2
bind = $mainMod SHIFT, 3, movetoworkspace, 3
bind = $mainMod SHIFT, 4, movetoworkspace, 4
bind = $mainMod SHIFT, 5, movetoworkspace, 5

bind = $mainMod, mouse_down, workspace, e+1
bind = $mainMod, mouse_up, workspace, e-1

bindm = $mainMod, mouse:272, movewindow
bindm = $mainMod, mouse:273, resizewindow
EOF

# ==================== WAYBAR CONFIG ====================
cat > "$WAYBAR_DIR/config" << 'EOF'
{
  "layer": "top",
  "position": "top",
  "height": 32,
  "margin-top": 4,
  "margin-bottom": 4,
  "margin-left": 4,
  "margin-right": 4,
  
  "modules-left": ["custom/launcher", "hyprland/workspaces"],
  "modules-center": ["clock"],
  "modules-right": ["pulseaudio", "network", "custom/power"],

  "custom/launcher": {
    "format": " 󰣇 ",
    "tooltip": false,
    "on-click": "rofi -show drun"
  },

  "hyprland/workspaces": {
    "format": "{name}",
    "on-click": "activate",
    "format-icons": {
      "1": "1", "2": "2", "3": "3", "4": "4", "5": "5"
    },
    "sort-by-number": true
  },

  "clock": {
    "format": "  {:%H:%M}",
    "tooltip-format": "📅 {:%Y-%m-%d}",
    "interval": 10
  },

  "pulseaudio": {
    "format": "{icon}  {volume}%",
    "format-muted": "󰖁  Muted",
    "format-icons": {
      "default": ["󰕿", "󰖀", "󰕾"]
    },
    "on-click": "pavucontrol",
    "on-click-right": "pactl set-sink-mute @DEFAULT_SINK@ toggle"
  },

  "network": {
    "format-wifi": "  {signalStrength}%",
    "format-ethernet": "  Connected",
    "format-disconnected": "  Disconnected"
  },

  "custom/power": {
    "format": "  ",
    "tooltip": false,
    "on-click": "wlogout"
  }
}
EOF

# ==================== WAYBAR STYLE ====================
cat > "$WAYBAR_DIR/style.css" << 'EOF'
* {
    border: none;
    min-height: 0;
    margin: 0;
    padding: 0;
    font-family: "JetBrainsMono Nerd Font";
    font-size: 12px;
    font-weight: bold;
}

window#waybar {
    background-color: transparent;
    color: #ffffff;
}

#clock,
#custom-launcher,
#custom-power,
#workspaces,
#pulseaudio,
#network {
    background-color: rgba(30, 30, 30, 0.95);
    color: #ffffff;
    border-radius: 10px;
    margin: 2px 1px;
    padding: 0 12px;
}

#workspaces button {
    color: #ffffff;
    background-color: transparent;
    padding: 0 6px;
    margin: 0 1px;
    border-radius: 6px;
}

#workspaces button.active {
    background-color: rgba(255, 255, 255, 0.2);
}
EOF

# ==================== SCRIPTS ====================
cat > "$HYPRLAND_DIR/scripts/wallpaper.sh" << 'EOF'
#!/bin/bash
swaybg -i /usr/share/backgrounds/archlinux/arch-wallpaper.jpg -m fill
EOF

chmod +x "$HYPRLAND_DIR/scripts/wallpaper.sh"

# ==================== AUTOLOGIN ====================
print_status "Настройка автологина..."

sudo mkdir -p /etc/systemd/system/getty@tty1.service.d/
sudo tee /etc/systemd/system/getty@tty1.service.d/override.conf > /dev/null << EOF
[Service]
ExecStart=
ExecStart=-/usr/bin/agetty --autologin $USERNAME --noclear %I \$TERM
EOF

# ==================== BASHRC ====================
print_status "Настройка автозапуска Hyprland..."

cat >> ~/.bash_profile << 'EOF'
if [ -z "${WAYLAND_DISPLAY}" ] && [ "${XDG_VTNR}" -eq 1 ]; then
    exec Hyprland
fi
EOF

# ==================== WALLPAPER ====================
print_status "Установка обоев..."

sudo pacman -S --noconfirm archlinux-wallpaper
mkdir -p ~/Pictures
cp /usr/share/backgrounds/archlinux/arch-wallpaper.jpg ~/Pictures/wallpaper.jpg

# ==================== FINAL STEPS ====================
print_status "Установка завершена!"

echo ""
print_success "Hyprland установлен!"
print_success "Waybar настроен!"
print_success "Звук настроен!"
print_success "Сеть настроена!"
echo ""
echo "Перезагрузите систему командой:"
echo "  systemctl reboot"
echo ""
echo "Или запустите Hyprland сразу:"
echo "  Hyprland"
echo ""

# ==================== CLEANUP ====================
print_status "Очистка кэша..."
sudo pacman -Sc --noconfirm

print_success "Установка завершена успешно!"