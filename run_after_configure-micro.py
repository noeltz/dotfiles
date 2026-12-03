#!/usr/bin/env python3
"""Select the nlzOS colorscheme without importing any editor preferences."""

import json
import os
from pathlib import Path

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
micro = Path(os.environ.get("MICRO_CONFIG_HOME") or config / "micro")
settings = micro / "settings.json"
scheme = micro / "colorschemes/nlzos-dms.micro"
data = json.loads(settings.read_text()) if settings.exists() else {}
if not isinstance(data, dict):
    raise SystemExit(f"Expected a JSON object in {settings}; leaving it unchanged")

scheme.parent.mkdir(parents=True, exist_ok=True)
try:
    with scheme.open("x") as output:
        output.write('include "monokai"\n')
except FileExistsError:
    pass

if data.get("colorscheme") != "nlzos-dms":
    data["colorscheme"] = "nlzos-dms"
    settings.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")