#!/usr/bin/env python3
import json
import subprocess
import time
from pathlib import Path

PREFERENCES = Path.home() / ".local/share/org.localsend.localsend_app/shared_preferences.json"
SENDER = "mobile"


def history():
    try:
        values = json.loads(PREFERENCES.read_text()).get("flutter.ls_receive_history", [])
        return [json.loads(item) if isinstance(item, str) else item for item in values]
    except (OSError, ValueError, TypeError):
        return []


seen = {item.get("id") for item in history() if isinstance(item, dict)}
stamp = PREFERENCES.stat().st_mtime_ns if PREFERENCES.exists() else 0

while True:
    time.sleep(0.25)
    try:
        stamp_now = PREFERENCES.stat().st_mtime_ns
    except OSError:
        continue
    if stamp_now == stamp:
        continue
    stamp = stamp_now

    new_messages = []
    for item in history():
        if not isinstance(item, dict):
            continue
        item_id = item.get("id")
        if item_id in seen:
            continue
        seen.add(item_id)
        if item.get("isMessage") and str(item.get("senderAlias", "")).casefold() == SENDER:
            text = item.get("fileName")
            if isinstance(text, str):
                new_messages.append(text)

    for text in reversed(new_messages):
        subprocess.run(["wl-copy"], input=text, text=True, check=False)
