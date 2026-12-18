#!/usr/bin/env bash
options=" Lock\n Logout\n Suspend\n Reboot\n Shutdown"
chosen=$(echo -e "$options" | rofi -dmenu -p "POWER //" -theme-str "window { width: 260px; } listview { lines: 5; }")
case "$chosen" in
    *"Lock") hyprlock ;;
    *"Logout") command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || pkill -TERM -x Hyprland ;;
    *"Suspend") sudo zzz ;;
    *"Reboot") sudo reboot ;;
    *"Shutdown") sudo poweroff ;;
esac
