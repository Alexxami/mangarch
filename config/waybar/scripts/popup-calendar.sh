#!/bin/sh

BAR_HEIGHT=35
BORDER_SIZE=1
YAD_WIDTH=222
YAD_HEIGHT=193

# TUS COLORES
COLOR0="#111317"
COLOR1="#F8747E"
COLOR2="#75AD47"
COLOR3="#D09214"
COLOR4="#50A4E9"
COLOR5="#CC83E3"
COLOR6="#00B298"
COLOR7="#ADB0BB"
COLOR8="#576176"
COLOR15="#CACCD3"

DATE="$(date +" %H:%M")"

case "$1" in
--popup)
    # Coordenadas fijas
    FIXED_X=50
    FIXED_Y=160
    
    # Iniciar yad en segundo plano
    GTK2_RC_FILES=/dev/null \
    GTK3_RC_FILES=/dev/null \
    GTK4_RC_FILES=/dev/null \
    yad --calendar \
        --undecorated \
        --fixed \
        --close-on-unfocus \
        --no-buttons \
        --width="$YAD_WIDTH" \
        --height="$YAD_HEIGHT" \
        --title="yad-calendar" \
        --borders=0 \
        --fore="#$COLOR15" \
        --back="#$COLOR0" &
    
    # Esperar un momento para que la ventana se cree
    sleep 0.1
    
    # Mover la ventana usando swaymsg
    swaymsg [title="yad-calendar"] move position "$FIXED_X" "$FIXED_Y"
    ;;
*)
    echo "$DATE"
    ;;
esac
