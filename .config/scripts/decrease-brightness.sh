#!/bin/bash

# Get the current brightness and max brightness using brightnessctl
current_brightness=$(brightnessctl g)
max_brightness=$(brightnessctl m)

# Calculate the decrement (e.g., decrease by 5% of max brightness)
decrement=$((max_brightness * 5 / 100))

# Decrease the brightness by the calculated decrement
new_brightness=$((current_brightness - decrement))

# Ensure the new brightness does not go below 0
if [ "$new_brightness" -lt 0 ]; then
    new_brightness=0
fi

# Set the new brightness using brightnessctl
brightnessctl s "$new_brightness"

# Calculate the new brightness percentage
current_brightness_percentage=$((new_brightness * 100 / max_brightness))

# Send a notification with notify-send
notify-send "Brightness Decreased" "Current Brightness: $current_brightness_percentage%" --expire-time=1000

# Optionally, print the new brightness level to the terminal
echo "New Brightness: $current_brightness_percentage%"
