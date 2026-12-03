#!/usr/bin/env python3
"""Register nlzOS templates without rewriting existing Matugen settings."""

import json
import os
from pathlib import Path
import re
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
        / "colorschemes/matugen.micro",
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
    elif name == "nlzos_micro":
        legacy = str(output.with_name("nlzos-dms.micro"))
        entry = templates[name]
        if entry.get("output_path") == legacy:
            header = r"(?m)^\[templates\.nlzos_micro\][ \t]*(?:#[^\n]*)?\r?\n"
            section = re.search(header + r"(?:(?!^[ \t]*\[)[\s\S])*", updated)
            if section:
                old = re.escape(json.dumps(legacy, ensure_ascii=False))
                block, count = re.subn(
                    rf"(?m)^([ \t]*output_path[ \t]*=[ \t]*){old}(?=[ \t]*(?:#|\r?$))",
                    lambda match: match[1] + json.dumps(str(output), ensure_ascii=False),
                    section[0],
                )
                if count == 1:
                    candidate = updated[:section.start()] + block + updated[section.end():]
                    expected = tomllib.loads(updated)
                    expected["templates"][name]["output_path"] = str(output)
                    if tomllib.loads(candidate) == expected:
                        updated = candidate
                        continue
            raise SystemExit(f"Could not safely migrate {name} in {path}")

if not path.exists() or updated != text:
    tomllib.loads(updated)
    path.write_text(updated)