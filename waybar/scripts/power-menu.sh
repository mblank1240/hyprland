#!/usr/bin/env bash
# Power menu for waybar, styled like the rofi app launcher (morgruv-dark theme).
# Reboot and Shutdown ask for confirmation first.

THEME="$HOME/.config/rofi/morgruv-dark.rasi"
FONT="JetBrainsMono Nerd Font Medium 13"
ICONS="$HOME/.config/waybar/assets/power-icons"

# Vim keys: j/k move, g/G first/last, l or Enter select, h/q/Esc cancel.
# The filter entry is hidden so bare letters can be keybindings instead of typing.
rofi_menu() { # $1 = prompt, $2 = number of rows
  rofi -dmenu -i -no-custom -show-icons \
    -kb-row-down "j,Down,Control+n" -kb-row-up "k,Up,Control+p" \
    -kb-row-first "g,Home" -kb-row-last "Shift+g,End" \
    -kb-accept-entry "l,Return,KP_Enter,Control+j,Control+m" \
    -kb-cancel "h,q,Escape,Control+bracketleft" \
    -theme "$THEME" -font "$FONT" -p "$1" \
    -theme-str "inputbar { enabled: false; } window { width: 320px; height: 0; } listview { lines: $2; fixed-height: false; scrollbar: false; }"
}

choice=$(printf '%b\n' \
  "Lock\0icon\x1f$ICONS/system-lock-screen.svg" \
  "Logout\0icon\x1f$ICONS/system-log-out.svg" \
  "Suspend\0icon\x1f$ICONS/system-suspend.svg" \
  "Reboot\0icon\x1f$ICONS/system-reboot.svg" \
  "Shutdown\0icon\x1f$ICONS/system-shutdown.svg" \
  | rofi_menu "Power" 5) || exit 0

confirm() {
  [ "$(printf "No\0icon\x1f$ICONS/dialog-cancel.svg\nYes\0icon\x1f$ICONS/dialog-ok-apply.svg\n" | rofi_menu "$1?" 2)" = "Yes" ]
}

case "$choice" in
  Lock)     hyprlock ;;
  Logout)   hyprctl dispatch exit ;;
  Suspend)  systemctl suspend ;;
  Reboot)   confirm "Reboot" && systemctl reboot ;;
  Shutdown) confirm "Shutdown" && systemctl poweroff ;;
esac
