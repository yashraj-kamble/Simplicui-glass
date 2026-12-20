#!/usr/bin/env python3
"""Separate Glass Dark Glass Wi-Fi control menu using nmcli and Walker."""

from __future__ import annotations

import sys
import time
from dataclasses import dataclass

from common import dmenu_password, dmenu_select, notify, run


@dataclass(frozen=True)
class WifiNetwork:
    ssid: str
    signal: int
    security: str
    in_use: bool
    saved: bool


def split_nmcli_terse(line: str) -> list[str]:
    """Split a terse nmcli line on unescaped colons and unescape values."""
    fields: list[str] = []
    buf: list[str] = []
    escaped = False
    for ch in line:
        if escaped:
            buf.append(ch)
            escaped = False
        elif ch == "\\":
            escaped = True
        elif ch == ":":
            fields.append("".join(buf))
            buf.clear()
        else:
            buf.append(ch)
    fields.append("".join(buf))
    return fields


def wifi_enabled() -> bool:
    res = run(["nmcli", "radio", "wifi"], timeout=2)
    return res.stdout.strip().lower() == "enabled"


def saved_wifi_ssids() -> set[str]:
    res = run(["nmcli", "-t", "-f", "NAME,TYPE", "con", "show"], timeout=3)
    saved: set[str] = set()
    for line in res.stdout.splitlines():
        parts = split_nmcli_terse(line)
        if len(parts) >= 2 and parts[1] == "802-11-wireless" and parts[0]:
            saved.add(parts[0])
    return saved


def scan_networks(rescan: str = "no") -> list[WifiNetwork]:
    saved = saved_wifi_ssids()
    res = run(
        [
            "nmcli",
            "-t",
            "-f",
            "IN-USE,SSID,SIGNAL,SECURITY",
            "dev",
            "wifi",
            "list",
            "--rescan",
            rescan,
        ],
        timeout=8,
    )
    by_ssid: dict[str, WifiNetwork] = {}
    for line in res.stdout.splitlines():
        parts = split_nmcli_terse(line)
        if len(parts) < 4:
            continue
        in_use = parts[0].strip() == "*"
        ssid = parts[1]
        if not ssid:
            continue
        try:
            signal = int(parts[2].strip() or "0")
        except ValueError:
            signal = 0
        security = parts[3].strip() or "Open"
        if security == "--":
            security = "Open"
        candidate = WifiNetwork(
            ssid=ssid,
            signal=signal,
            security=security,
            in_use=in_use,
            saved=ssid in saved,
        )
        prev = by_ssid.get(ssid)
        if prev is None or candidate.in_use or (not prev.in_use and candidate.signal > prev.signal):
            by_ssid[ssid] = candidate

    return sorted(
        by_ssid.values(),
        key=lambda n: (not n.in_use, -n.signal, n.ssid.lower()),
    )


def format_network(net: WifiNetwork) -> str:
    tags = [f"{net.signal}%"]
    if net.in_use:
        tags.append("Connected")
    elif net.saved:
        tags.append("Saved")
    elif net.security == "Open":
        tags.append("Open")
    return f"{net.ssid} ({' · '.join(tags)})"


def manage_connected(net: WifiNetwork) -> bool:
    """Handle actions for the currently connected network. Returns True to reopen menu."""
    options = [
        f"Disconnect from {net.ssid}",
        f"Forget {net.ssid}",
        "Back",
    ]
    choice = dmenu_select(options, f"Wi-Fi: {net.ssid}")
    if choice is None:
        return False
    if choice == 0:
        run(["nmcli", "con", "down", net.ssid], timeout=10)
        return False
    if choice == 1:
        run(["nmcli", "con", "delete", net.ssid], timeout=10)
        return False
    return True


def connect_network(net: WifiNetwork) -> None:
    if net.saved:
        res = run(["nmcli", "con", "up", net.ssid], timeout=25)
        if res.returncode == 0:
            notify("Wi-Fi", f"Connected to {net.ssid}")
            return
        # If saved credentials failed, fall back to password prompt when secured
        if net.security == "Open":
            return

    if net.security == "Open":
        res = run(["nmcli", "dev", "wifi", "connect", net.ssid], timeout=25)
        if res.returncode == 0:
            notify("Wi-Fi", f"Connected to {net.ssid}")
        return

    password = dmenu_password(f"Password for {net.ssid}")
    if password is None:
        return

    res = run(["nmcli", "dev", "wifi", "connect", net.ssid, "password", password], timeout=25)
    if res.returncode == 0:
        notify("Wi-Fi", f"Connected to {net.ssid}")
    else:
        if not net.saved:
            run(["nmcli", "con", "delete", net.ssid], timeout=5)


def main() -> int:
    enabled = wifi_enabled()
    networks: list[WifiNetwork] | None = None
    while True:
        if not enabled:
            choice = dmenu_select(
                ["Turn Wi-Fi On"],
                "Wi-Fi is Off",
            )
            if choice == 0:
                run(["nmcli", "radio", "wifi", "on"], timeout=10)
                time.sleep(0.5)
                enabled = wifi_enabled()
                networks = None
                continue
            return 0

        if networks is None:
            networks = scan_networks(rescan="no")

        actions: list[str] = [
            "Turn Wi-Fi Off",
            "Rescan Wi-Fi Networks",
        ]
        entries = actions + [format_network(n) for n in networks]
        active = next((n for n in networks if n.in_use), None)
        placeholder = f"Wi-Fi · {active.ssid}" if active else "Wi-Fi · Disconnected"

        idx = dmenu_select(entries, placeholder)
        if idx is None:
            return 0
        if idx == 0:
            run(["nmcli", "radio", "wifi", "off"], timeout=10)
            enabled = False
            return 0
        if idx == 1:
            networks = scan_networks(rescan="yes")
            continue

        selected = networks[idx - len(actions)]
        if selected.in_use:
            if manage_connected(selected):
                continue
            return 0

        connect_network(selected)
        return 0


if __name__ == "__main__":
    sys.exit(main())
