#!/usr/bin/env python3
"""Register nlzOS templates without rewriting existing Matugen settings."""

import json
import os
from pathlib import Path
import tomllib

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
matugen = config / "matugen"
path = matugen / "config.toml"
text = path.read_text() if path.exists() else "[config]\n"
templates = tomllib.loads(text).get("templates", {})
outputs = {
    "nlzos_starship": ("nlzos-starship.toml", config / "nlzos/starship.toml"),
    "nlzos_micro": (
        "nlzos-dms.micro",
        Path(os.environ.get("MICRO_CONFIG_HOME") or config / "micro")
        / "colorschemes/nlzos-dms.micro",
    ),
}
updated = text
for name, (source, output) in outputs.items():
    output.parent.mkdir(parents=True, exist_ok=True)
    if name not in templates:
        updated += (
            f"\n[templates.{name}]\n"
            f"input_path = {json.dumps(str(matugen / 'templates' / source), ensure_ascii=False)}\n"
            f"output_path = {json.dumps(str(output), ensure_ascii=False)}\n"
        )

if not path.exists() or updated != text:
    tomllib.loads(updated)
    path.write_text(updated)