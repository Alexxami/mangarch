#!/bin/bash
set -e  # Detiene el script si hay algún error

echo "=========================================="
echo "  Instalación de Sway + Dotfiles"
echo "=========================================="

# ============================================
# 1. ACTUALIZAR SISTEMA E INSTALAR DEPENDENCIAS
# ============================================
echo ""
echo "=== Actualizando sistema ==="
sudo pacman -Syu --noconfirm

echo ""
echo "=== Instalando dependencias básicas ==="
sudo pacman -S --needed --noconfirm base-devel git

# ============================================
# 2. INSTALAR PARU (AUR HELPER)
# ============================================
echo ""
echo "=== Instalando paru (AUR helper) ==="
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si --noconfirm
cd ..
rm -rf paru

# ============================================
# 3. INSTALAR SWAY Y PAQUETES ESENCIALES
# ============================================
echo ""
echo "=== Instalando Sway y paquetes esenciales ==="
paru -S --needed --noconfirm \
    sway \
    waybar \
    swaybg \
    swaylock \
    swaync \
    wayland \
    wayland-protocols \
    wlroots \
    libinput \
    libdrm \
    libxkbcommon \
    pixman \
    libdisplay-info \
    seatd \
    xorg-xwayland \
    libxcb \
    pcre2 \
    foot \
    grim \
    slurp \
    wl-clipboard \
    mako \
    brightnessctl \
    pipewire \
    pipewire-pulse \
    pipewire-alsa \
    wireplumber \
    pavucontrol \
    networkmanager \
    network-manager-applet \
    polkit-kde-agent \
    qt5-wayland \
    qt6-wayland \
    papirus-icon-theme \
    ttf-font-awesome \
    noto-fonts \
    noto-fonts-emoji

# ============================================
# 4. HABILITAR SERVICIOS
# ============================================
echo ""
echo "=== Habilitando servicios ==="
sudo systemctl enable seatd
sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth 2>/dev/null || true
sudo systemctl enable pipewire pipewire-pulse wireplumber

echo ""
echo "=== Agregando usuario a grupos necesarios ==="
sudo usermod -aG seat,input,video,audio,network $USER

# ============================================
# 5. MOVER DOTFILES
# ============================================
echo ""
echo "=== Moviendo dotfiles a ~/.config ==="

# Verificar que estamos en el directorio correcto
if [ ! -d "config" ] || [ ! -d "theme" ]; then
    echo "Error: No se encuentran los directorios 'config' y 'theme'"
    echo "Ejecuta este script desde el directorio que contiene estas carpetas"
    exit 1
fi

USER_CONFIG="$HOME/.config"
ROOT_CONFIG="/root/.config"
THEME_NAME="GruvboxLight"
THEME_SOURCE="theme/$THEME_NAME"

# Mover configuraciones del usuario
echo "Moviendo configuraciones para el usuario..."
for dir in config/*; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        target="$USER_CONFIG/$dirname"
        
        # Backup si ya existe
        if [ -e "$target" ]; then
            echo "  Backup de $target existente a ${target}.backup"
            mv "$target" "${target}.backup"
        fi
        
        echo "  Copiando $dirname a $USER_CONFIG/"
        cp -r "$dir" "$target"
    fi
done

# Mover configuraciones para root
echo "Moviendo configuraciones para root..."
sudo mkdir -p "$ROOT_CONFIG"

for dir in config/*; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        target="$ROOT_CONFIG/$dirname"
        
        # Backup si ya existe en root
        if sudo test -e "$target"; then
            echo "  Backup de $target (root) a ${target}.backup"
            sudo mv "$target" "${target}.backup"
        fi
        
        echo "  Copiando $dirname a $ROOT_CONFIG/"
        sudo cp -r "$dir" "$target"
    fi
done

# ============================================
# 6. INSTALAR TEMA GTK
# ============================================
echo ""
echo "=== Instalando tema GTK $THEME_NAME ==="

# Para el usuario
USER_THEMES="$HOME/.themes"
mkdir -p "$USER_THEMES"
if [ -d "$USER_THEMES/$THEME_NAME" ]; then
    echo "  Backup de tema existente en $USER_THEMES/${THEME_NAME}.backup"
    mv "$USER_THEMES/$THEME_NAME" "$USER_THEMES/${THEME_NAME}.backup"
fi
cp -r "$THEME_SOURCE" "$USER_THEMES/"
echo "  Tema instalado para el usuario"

# Para root
ROOT_THEMES="/root/.themes"
sudo mkdir -p "$ROOT_THEMES"
if sudo test -d "$ROOT_THEMES/$THEME_NAME"; then
    echo "  Backup de tema en root a $ROOT_THEMES/${THEME_NAME}.backup"
    sudo mv "$ROOT_THEMES/$THEME_NAME" "$ROOT_THEMES/${THEME_NAME}.backup"
fi
sudo cp -r "$THEME_SOURCE" "$ROOT_THEMES/"
echo "  Tema instalado para root"

# ============================================
# 7. CONFIGURAR GTK
# ============================================
echo ""
echo "=== Configurando GTK para usar $THEME_NAME ==="

# Configuración GTK-3.0 para usuario
mkdir -p "$USER_CONFIG/gtk-3.0"
cat > "$USER_CONFIG/gtk-3.0/settings.ini" << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-icon-theme-name=Papirus
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
gtk-application-prefer-dark-theme=1
EOF

# Configuración GTK-4.0 para usuario
mkdir -p "$USER_CONFIG/gtk-4.0"
cat > "$USER_CONFIG/gtk-4.0/settings.ini" << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-icon-theme-name=Papirus
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
EOF

# Configuración para root
sudo mkdir -p "$ROOT_CONFIG/gtk-3.0"
sudo tee "$ROOT_CONFIG/gtk-3.0/settings.ini" > /dev/null << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-icon-theme-name=Papirus
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
gtk-application-prefer-dark-theme=1
EOF

sudo mkdir -p "$ROOT_CONFIG/gtk-4.0"
sudo tee "$ROOT_CONFIG/gtk-4.0/settings.ini" > /dev/null << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-icon-theme-name=Papirus
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
EOF

# ============================================
# 8. CONFIGURAR VARIABLES DE ENTORNO
# ============================================
echo ""
echo "=== Configurando variables de entorno ==="
mkdir -p "$HOME/.config/environment.d"
cat > "$HOME/.config/environment.d/gtk.conf" << EOF
# GTK Theme
GTK_THEME=$THEME_NAME
EOF

# ============================================
# 9. CONFIGURACIÓN ADICIONAL
# ============================================
echo ""
echo "=== Configuración adicional ==="

# Crear directorio para wallpapers si no existe
if [ -d "config/wallpapers" ]; then
    echo "Configurando wallpapers..."
    mkdir -p "$HOME/Pictures"
    if [ -d "$HOME/Pictures/wallpapers" ]; then
        mv "$HOME/Pictures/wallpapers" "$HOME/Pictures/wallpapers.backup"
    fi
    cp -r config/wallpapers "$HOME/Pictures/"
fi

# Configurar sway para usar los wallpapers
if [ -f "$USER_CONFIG/sway/config" ]; then
    echo "Verificando configuración de sway..."
    if ! grep -q "swaybg" "$USER_CONFIG/sway/config"; then
        echo "exec swaybg -i $HOME/Pictures/wallpapers/default.jpg" >> "$USER_CONFIG/sway/config"
    fi
fi

# ============================================
# 10. FINALIZAR
# ============================================
echo ""
echo "=========================================="
echo "  ¡Instalación completada exitosamente!"
echo "=========================================="
echo ""
echo "Para finalizar:"
echo "  1. Reinicia el sistema: sudo reboot"
echo "  2. O reinicia solo sway: Mod+Shift+e (si ya estás en sway)"
echo ""
echo "Configuración instalada:"
echo "  - Sway + Waybar + SwayNC"
echo "  - Tema GTK: $THEME_NAME"
echo "  - Iconos: Papirus"
echo "  - Terminal: foot"
echo "  - Navegador: (instala uno si lo necesitas)"
echo ""
echo "Backups guardados con extensión .backup si existían configuraciones previas"
echo ""
echo "¡Disfruta de tu nuevo entorno!"
