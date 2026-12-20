#!/usr/bin/env python3
import hashlib
import os
import re
import sys
from pathlib import Path

apps = Path.home() / ".local/share/applications"
apps.mkdir(parents=True, exist_ok=True)

for raw_path in sys.argv[1:]:
    path = Path(raw_path).expanduser().resolve()
    if not path.exists():
        continue
    label = path.stem or path.name
    safe_label = re.sub(r"[^A-Za-z0-9._-]+", "-", label).strip(".-") or "file"
    digest = hashlib.sha256(os.fsencode(path)).hexdigest()[:10]
    desktop_file = apps / f"file-{safe_label[:48]}-{digest}.desktop"
    # Executable files such as AppImages should be launched directly. Other files
    # are opened by their default application through xdg-open.
    if os.access(path, os.X_OK) and path.is_file():
        command = '"' + str(path).replace('\\', '\\\\').replace('"', '\\"').replace('`', '\\`').replace('$', '\\$') + '"'
    else:
        command = f'xdg-open "{path.as_uri()}"'
    content = "\n".join([
        "[Desktop Entry]",
        "Type=Application",
        f"Name={label.replace('\\', '\\\\').replace('\n', ' ')}",
        f"Exec={command}",
        "Terminal=false",
        "Categories=Utility;",
        "",
    ])
    desktop_file.write_text(content, encoding="utf-8")
    desktop_file.chmod(0o644)
