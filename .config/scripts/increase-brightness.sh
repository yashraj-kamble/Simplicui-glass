#!/bin/bash

# Get the current brightness and max brightness using brightnessctl
current_brightness=$(brightnessctl g)
max_brightness=$(brightnessctl m)

# Calculate the increment (e.g., increase by 10% of max brightness)
increment=$((max_brightness / 10))

# Increase the brightness by the calculated increment
new_brightness=$((current_brightness + increment))

# Ensure the new brightness does not exceed the max brightness
if [ "$new_brightness" -gt "$max_brightness" ]; then
    new_brightness="$max_brightness"
fi

# Set the new brightness using brightnessctl
brightnessctl s "$new_brightness"

# Calculate the new brightness percentage
current_brightness_percentage=$((new_brightness * 100 / max_brightness))

# Send a notification with send (assuming swaync or compatible notification system)
notify-send "Brightness Increased" "Current Brightness: $current_brightness_percentage%" --expire-time=1000

# Optionally, print the new brightness level to the terminal
echo "New Brightness: $current_brightness_percentage%"
