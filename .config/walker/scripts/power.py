#!/usr/bin/env python3
"""macOS Dark Glass Logout & Power menu using Walker."""

from __future__ import annotations

import os
import shutil
import subprocess
import sys

from common import dmenu_select


def lock_screen() -> None:
    for locker in ("hyprlock", "swaylock"):
        if shutil.which(locker):
            subprocess.Popen([locker], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return
    subprocess.Popen(["loginctl", "lock-session"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def log_out() -> None:
    """Exit the active Hyprland session (Lua or classic) or terminate the logind session."""
    if shutil.which("hyprctl"):
        for args in (
            ["hyprctl", "dispatch", "hl.dsp.exit()"],
            ["hyprctl", "dispatch", "exit"],
        ):
            res = subprocess.run(args, capture_output=True, text=True, timeout=5, check=False)
            if res.returncode == 0 and not res.stdout.strip().lower().startswith("error"):
                return
    session_id = os.environ.get("XDG_SESSION_ID")
    if session_id:
        subprocess.Popen(["loginctl", "terminate-session", session_id])
        return
    user = os.environ.get("USER")
    if user:
        subprocess.Popen(["loginctl", "terminate-user", user])


def main() -> int:
    actions = [
        ("Lock Screen", lock_screen),
        ("Sleep", lambda: subprocess.Popen(["systemctl", "suspend"])),
        ("Log Out", log_out),
        ("Restart", lambda: subprocess.Popen(["systemctl", "reboot"])),
        ("Shut Down", lambda: subprocess.Popen(["systemctl", "poweroff"])),
    ]
    labels = [label for label, _ in actions]
    idx = dmenu_select(labels, "Power", theme="macos-power", nosearch=True)
    if idx is None:
        return 0
    actions[idx][1]()
    return 0


if __name__ == "__main__":
    sys.exit(main())
