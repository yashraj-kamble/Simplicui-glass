#!/usr/bin/env python3
"""Shared Walker dmenu and subprocess helpers for macOS glass control scripts."""

from __future__ import annotations

import shutil
import subprocess
from typing import Sequence


DEFAULT_THEME = "macos-control"


def run(cmd: Sequence[str], timeout: int = 20) -> subprocess.CompletedProcess[str]:
    """Run a command and return CompletedProcess with captured UTF-8 output."""
    return subprocess.run(
        cmd,
        text=True,
        capture_output=True,
        timeout=timeout,
        check=False,
    )


def notify(title: str, body: str = "", urgency: str = "normal") -> None:
    """Send a desktop notification if notify-send is available."""
    if not shutil.which("notify-send"):
        return
    cmd = ["notify-send", "-u", urgency, "-a", "Walker Control", title]
    if body:
        cmd.append(body)
    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def dmenu_select(
    items: Sequence[str],
    placeholder: str,
    theme: str = DEFAULT_THEME,
    nosearch: bool = False,
) -> int | None:
    """Display items in Walker dmenu mode and return the selected 0-based index."""
    if not items:
        return None
    cmd = [
        "walker",
        "--dmenu",
        "--index",
        "-N",
        "-H",
        "-t",
        theme,
        "-p",
        placeholder,
    ]
    if nosearch:
        cmd.append("-n")
    proc = subprocess.run(
        cmd,
        input="\n".join(items),
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    raw = proc.stdout.strip()
    if not raw:
        return None
    try:
        idx = int(raw.splitlines()[0].strip())
    except ValueError:
        return None
    return idx if 0 <= idx < len(items) else None


def dmenu_password(
    placeholder: str,
    theme: str = DEFAULT_THEME,
) -> str | None:
    """Prompt for a masked password using Walker input-only password mode."""
    proc = subprocess.run(
        [
            "walker",
            "--dmenu",
            "--password",
            "--inputonly",
            "-N",
            "-H",
            "-t",
            theme,
            "-p",
            placeholder,
        ],
        input="",
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    password = proc.stdout.rstrip("\r\n")
    return password if password else None
