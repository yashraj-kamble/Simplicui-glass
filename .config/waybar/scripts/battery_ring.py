#!/usr/bin/env python3
"""Render a percentage-proportional halo ring for Waybar's battery module."""

from pathlib import Path


POWER_SUPPLY = Path("/sys/class/power_supply")
OUTPUT = Path("/tmp/waybar-battery-ring.svg")


def read(path: Path, default: str = "") -> str:
    try:
        return path.read_text().strip()
    except OSError:
        return default


def main() -> None:
    batteries = [p for p in POWER_SUPPLY.iterdir() if read(p / "type").lower() == "battery"]
    if batteries:
        battery = batteries[0]
        try:
            capacity = max(0, min(100, int(read(battery / "capacity", "0"))))
        except ValueError:
            capacity = 0
        status = read(battery / "status", "Unknown").lower()
        ac_online = any(
            read(supply / "type").lower() in {"mains", "usb", "usb_c"}
            and read(supply / "online", "0") == "1"
            for supply in POWER_SUPPLY.iterdir()
            if supply != battery
        )
    else:
        capacity, status, ac_online = 0, "Unknown", False

    if status == "charging":
        accent = "#50fa7b"
    elif ac_online or status == "full":
        accent = "#f4f6fc"
    elif capacity <= 15:
        accent = "#ff5555"
    else:
        accent = "#f4f6fc"

    # Keep the outer edge well inside the canvas so Waybar cannot crop it.
    radius = 7
    circumference = 2 * 3.141592653589793 * radius
    filled = circumference * capacity / 100
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18">
  <circle cx="9" cy="9" r="{radius}" fill="none" stroke="#f4f6fc" stroke-opacity="0.42" stroke-width="3"/>
  <circle cx="9" cy="9" r="{radius}" fill="none" stroke="{accent}" stroke-width="3" stroke-linecap="round" stroke-dasharray="{filled:.2f} {circumference:.2f}" transform="rotate(-90 9 9)"/>
</svg>
'''
    temporary = OUTPUT.with_suffix(".tmp")
    temporary.write_text(svg)
    temporary.replace(OUTPUT)
    print(OUTPUT)


if __name__ == "__main__":
    main()
