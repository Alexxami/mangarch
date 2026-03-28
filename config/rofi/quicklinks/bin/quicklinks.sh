#!/usr/bin/env bash

## Author  : Aditya Shakya (adi1090x)
## Github  : @adi1090x
#
## Applets : Quick Links (Web)

# Import Current Theme
source "$HOME"/.config/rofi/files/shared/theme.bash
theme="$type/$style"

# Import custom colors
colors_file="$HOME/.config/rofi/colors.rofi"
if [[ -f "$colors_file" ]]; then
    colors_theme="$colors_file"
else
    # Fallback colors si no existe el archivo
    colors_theme="$HOME/.config/rofi/quicklinks/shared/colors-fallback.rasi"
fi

# Theme Elements
prompt='Web'
mesg="Quick access to websites"

if [[ ( "$theme" == *'type-1'* ) || ( "$theme" == *'type-3'* ) || ( "$theme" == *'type-5'* ) ]]; then
	list_col='1'
	list_row='6'
elif [[ ( "$theme" == *'type-2'* ) || ( "$theme" == *'type-4'* ) ]]; then
	list_col='6'
	list_row='1'
fi

if [[ ( "$theme" == *'type-1'* ) || ( "$theme" == *'type-5'* ) ]]; then
	efonts="JetBrains Mono Nerd Font 10"
else
	efonts="JetBrains Mono Nerd Font 28"
fi

# Options
layout=`cat ${theme} | grep 'USE_ICON' | cut -d'=' -f2`
if [[ "$layout" == 'NO' ]]; then
	option_1=" Moodle"
	option_2=" Mail"
	option_3=" Youtube"
	option_4="󰒸 Tiro al palo"
	option_5=" r/unixporn"
	option_6=" Twitch"
else
	option_1=""
	option_2=""
	option_3=""
	option_4=""
	option_5=""
	option_6=""
fi

# Rofi CMD con colores personalizados
rofi_cmd() {
	rofi -theme-str "@import \"$colors_theme\"" \
		-theme-str "listview {columns: $list_col; lines: $list_row;}" \
		-theme-str 'textbox-prompt-colon {str: "󰖟";}' \
		-theme-str "element-text {font: \"$efonts\";}" \
		-dmenu \
		-p "$prompt" \
		-mesg "$mesg" \
		-markup-rows \
		-theme ${theme}
}

# Pass variables to rofi dmenu
run_rofi() {
	echo -e "$option_3\n$option_5\n$option_6\n$option_4\n$option_2\n$option_1" | rofi_cmd
}

# Execute Command
run_cmd() {
	if [[ "$1" == '--opt1' ]]; then
		xdg-open 'https://educacionadistancia.juntadeandalucia.es/centros/sevilla/login/index.php/'
	elif [[ "$1" == '--opt2' ]]; then
		xdg-email
	elif [[ "$1" == '--opt3' ]]; then
		xdg-open 'https://www.youtube.com/'
	elif [[ "$1" == '--opt4' ]]; then
		xdg-open 'https://tiroalpalo.me/'
	elif [[ "$1" == '--opt5' ]]; then
		xdg-open 'https://www.reddit.com/r/unixporn/'
	elif [[ "$1" == '--opt6' ]]; then
		xdg-open 'https://www.twitch.tv/'
	fi
}

# Actions
chosen="$(run_rofi)"
case ${chosen} in
    $option_1)
		run_cmd --opt1
        ;;
    $option_2)
		run_cmd --opt2
        ;;
    $option_3)
		run_cmd --opt3
        ;;
    $option_4)
		run_cmd --opt4
        ;;
    $option_5)
		run_cmd --opt5
        ;;
    $option_6)
		run_cmd --opt6
        ;;
esac