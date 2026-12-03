#!/usr/bin/env python3
"""Select the nlzOS colorscheme without importing any editor preferences."""

import json
import os
from pathlib import Path
import re

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
micro = Path(os.environ.get("MICRO_CONFIG_HOME") or config / "micro")
settings = micro / "settings.json"
scheme = micro / "colorschemes/matugen.micro"
data = json.loads(settings.read_text()) if settings.exists() else {}
if not isinstance(data, dict):
    raise SystemExit(f"Expected a JSON object in {settings}; leaving it unchanged")

scheme.parent.mkdir(parents=True, exist_ok=True)
try:
    with scheme.open("x") as output:
        output.write('include "monokai"\n')
except FileExistsError:
    pass

if data.get("colorscheme") != "matugen":
    data["colorscheme"] = "matugen"
    settings.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")

watcher = (Path.home() / ".config/nlzos/micro-theme-watch.lua").read_bytes().rstrip(b"\r\n") + b"\n"
init = micro / "init.lua"
original = init.read_bytes() if init.exists() else b""
block = rb"(?ms)^-- BEGIN nlzOS Micro theme watcher\r?\n.*?^-- END nlzOS Micro theme watcher(?:\r?\n|\Z)"
updated, count = re.subn(block, lambda _: watcher, original)
if not count:
    updated = original + (b"\n" if original and not original.endswith(b"\n") else b"") + watcher
if updated != original:
    init.write_bytes(updated)