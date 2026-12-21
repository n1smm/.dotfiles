#!/bin/bash
# volume.sh up|down

change=$1

# Get the default sink ID
sink=$(wpctl status | awk '/\* \[volumes\]/ {getline; print $2}')

if [[ $change == "up" ]]; then
    wpctl set-volume "$sink" 5%+
elif [[ $change == "down" ]]; then
    wpctl set-volume "$sink" 5%-
fi

vol=$(wpctl get-volume "$sink" | grep -oP '\d+%')
hyprctl notify -1 1000 "rgb(00ff00)" "fontsize:30 Volume: $vol"
