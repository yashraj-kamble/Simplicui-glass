#!/usr/bin/env python3
"""Separate Glass Dark Glass Bluetooth control menu using bluetoothctl and Walker."""

from __future__ import annotations

import re
import sys
import time
from dataclasses import dataclass

from common import dmenu_select, run


MAC_LIKE_RE = re.compile(r"^[0-9A-Fa-f]{2}([:-][0-9A-Fa-f]{2}){5}$")
BATTERY_RE = re.compile(r"\((\d+)\)")


@dataclass(frozen=True)
class BtDevice:
    mac: str
    name: str
    connected: bool
    paired: bool
    trusted: bool
    battery: int | None


def controller_powered() -> bool | None:
    """Return True/False if a Bluetooth controller exists, or None if none found."""
    res = run(["bluetoothctl", "show"], timeout=5)
    if "No default controller available" in res.stdout or res.returncode != 0 and not res.stdout.strip():
        return None
    for line in res.stdout.splitlines():
        if line.strip().startswith("Powered:"):
            return line.split(":", 1)[1].strip().lower() == "yes"
    return False


def get_device_info(mac: str, fallback_name: str) -> BtDevice | None:
    res = run(["bluetoothctl", "info", mac], timeout=5)
    if res.returncode != 0:
        return None
    name = ""
    alias = ""
    connected = False
    paired = False
    trusted = False
    battery: int | None = None

    for raw in res.stdout.splitlines():
        line = raw.strip()
        if line.startswith("Name:"):
            name = line.split(":", 1)[1].strip()
        elif line.startswith("Alias:"):
            alias = line.split(":", 1)[1].strip()
        elif line.startswith("Connected:"):
            connected = line.split(":", 1)[1].strip().lower() == "yes"
        elif line.startswith("Paired:"):
            paired = line.split(":", 1)[1].strip().lower() == "yes"
        elif line.startswith("Trusted:"):
            trusted = line.split(":", 1)[1].strip().lower() == "yes"
        elif line.startswith("Battery Percentage:"):
            m = BATTERY_RE.search(line)
            if m:
                battery = int(m.group(1))

    display_name = name or alias or fallback_name
    # Filter out unnamed BLE MAC-only advertisements unless paired/connected
    if not paired and not connected and MAC_LIKE_RE.match(display_name):
        return None

    return BtDevice(
        mac=mac,
        name=display_name,
        connected=connected,
        paired=paired,
        trusted=trusted,
        battery=battery,
    )


def list_devices() -> list[BtDevice]:
    res = run(["bluetoothctl", "devices"], timeout=5)
    devices: list[BtDevice] = []
    seen: set[str] = set()
    for line in res.stdout.splitlines():
        parts = line.strip().split(None, 2)
        if len(parts) < 2 or parts[0] != "Device":
            continue
        mac = parts[1]
        if mac in seen:
            continue
        seen.add(mac)
        fallback = parts[2] if len(parts) > 2 else mac
        info = get_device_info(mac, fallback)
        if info is not None:
            devices.append(info)

    return sorted(
        devices,
        key=lambda d: (not d.connected, not d.paired, d.name.lower()),
    )


def format_device(dev: BtDevice) -> str:
    if dev.connected:
        extra = f"{dev.battery}% · " if dev.battery is not None else ""
        return f"● 󰂱 {dev.name} ({extra}Connected)"
    if dev.paired:
        return f"  󰂯 {dev.name} (Paired)"
    return f"  󰂰 {dev.name} (Available)"


def device_submenu(dev: BtDevice) -> bool:
    """Open action menu for a device. Returns True to return to main menu."""
    trust_label = "󰒘  Untrust Device" if dev.trusted else "󰒘  Trust Device"
    options: list[str] = []
    actions: list[str] = []

    if dev.connected:
        options.append(f"󰂲  Disconnect {dev.name}")
        actions.append("disconnect")
    elif dev.paired:
        options.append(f"󰂱  Connect {dev.name}")
        actions.append("connect")
    else:
        options.append(f"󰂰  Pair & Connect {dev.name}")
        actions.append("pair")

    if dev.paired:
        options.append(trust_label)
        actions.append("trust")
        options.append(f"󰆴  Forget {dev.name}")
        actions.append("remove")

    options.append("󰌍  Back")
    actions.append("back")

    idx = dmenu_select(options, f"Bluetooth · {dev.name}")
    if idx is None:
        return False

    act = actions[idx]
    if act == "back":
        return True
    if act == "disconnect":
        run(["bluetoothctl", "disconnect", dev.mac], timeout=10)
        return False
    if act == "connect":
        run(["bluetoothctl", "connect", dev.mac], timeout=15)
        return False
    if act == "pair":
        pair_and_connect(dev)
        return False
    if act == "trust":
        sub = "untrust" if dev.trusted else "trust"
        run(["bluetoothctl", sub, dev.mac], timeout=5)
        return True
    if act == "remove":
        run(["bluetoothctl", "remove", dev.mac], timeout=10)
        return True
    return False


def pair_and_connect(dev: BtDevice) -> None:
    pair_res = run(["bluetoothctl", "pair", dev.mac], timeout=20)
    if pair_res.returncode != 0 and "Already Exists" not in pair_res.stdout:
        return
    run(["bluetoothctl", "trust", dev.mac], timeout=5)
    run(["bluetoothctl", "connect", dev.mac], timeout=15)


def manage_paired_menu(devices: list[BtDevice]) -> bool:
    paired = [d for d in devices if d.paired]
    if not paired:
        return True
    entries = [format_device(d) for d in paired] + ["󰌍  Back"]
    idx = dmenu_select(entries, "Manage Paired Devices")
    if idx is None:
        return False
    if idx == len(paired):
        return True
    return device_submenu(paired[idx])


def main() -> int:
    while True:
        powered = controller_powered()
        if powered is None:
            dmenu_select(["󰂲  No Bluetooth Adapter Found"], "Bluetooth Unavailable")
            return 1

        if not powered:
            idx = dmenu_select(["󰂯  Turn Bluetooth On"], "Bluetooth is Off")
            if idx == 0:
                run(["rfkill", "unblock", "bluetooth"], timeout=5)
                run(["bluetoothctl", "power", "on"], timeout=5)
                time.sleep(0.8)
                continue
            return 0

        devices = list_devices()
        connected_count = sum(1 for d in devices if d.connected)
        placeholder = (
            f"Bluetooth · {connected_count} Connected"
            if connected_count
            else "Bluetooth · On"
        )

        top_actions = [
            "󰂲  Turn Bluetooth Off",
            "󰑐  Scan for Devices (6s)",
        ]
        entries = top_actions + [format_device(d) for d in devices]
        has_paired = any(d.paired for d in devices)
        if has_paired:
            entries.append("󰒓  Manage / Forget Paired Devices")

        idx = dmenu_select(entries, placeholder)
        if idx is None:
            return 0
        if idx == 0:
            run(["bluetoothctl", "power", "off"], timeout=5)
            return 0
        if idx == 1:
            run(["bluetoothctl", "--timeout", "6", "scan", "on"], timeout=12)
            continue
        if has_paired and idx == len(entries) - 1:
            if manage_paired_menu(devices):
                continue
            return 0

        selected = devices[idx - len(top_actions)]
        if selected.connected:
            if device_submenu(selected):
                continue
            return 0
        if selected.paired:
            res = run(["bluetoothctl", "connect", selected.mac], timeout=15)
            if res.returncode == 0:
                return 0
            if device_submenu(selected):
                continue
            return 0

        pair_and_connect(selected)
        return 0


if __name__ == "__main__":
    sys.exit(main())
