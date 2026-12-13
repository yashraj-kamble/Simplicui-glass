#!/bin/bash

# Decrease volume by 5%
amixer set Master 5%- >/dev/null

# Get the current volume level
current_volume=$(amixer get Master | grep -oP '\d+(?=%)' | head -n 1)

# Send notification with the current volume
notify-send "Volume Decreased" "Current volume: ${current_volume}%" --expire-time=1000

# Sleep for 1 second to ensure the notification is displayed
sleep 1

