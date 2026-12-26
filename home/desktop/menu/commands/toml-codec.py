"""Convert Noctalia's settings between TOML and the JSON used by jq."""

import datetime
import json
import sys
import tomllib
from pathlib import Path

import tomli_w


TEMPORAL = (datetime.date, datetime.time)


def encode(value):
    if isinstance(value, TEMPORAL):
        return value.isoformat()
    raise TypeError(f"Unsupported TOML value: {type(value).__name__}")


def restore_temporal(previous, current):
    """Keep TOML dates and times that were not changed by the JSON edit."""
    if isinstance(previous, TEMPORAL) and current == previous.isoformat():
        return previous
    if isinstance(previous, dict) and isinstance(current, dict):
        return {
            key: restore_temporal(previous.get(key), value)
            for key, value in current.items()
        }
    if isinstance(previous, list) and isinstance(current, list):
        return [
            restore_temporal(previous[index] if index < len(previous) else None, value)
            for index, value in enumerate(current)
        ]
    return current


def main():
    mode, filename = sys.argv[1:]
    path = Path(filename)
    original = tomllib.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    if mode == "read":
        print(json.dumps(original, default=encode, allow_nan=False, separators=(",", ":"), sort_keys=True))
    elif mode == "write":
        sys.stdout.write(tomli_w.dumps(restore_temporal(original, json.load(sys.stdin))))
    else:
        raise ValueError(f"Unknown TOML conversion mode: {mode}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, TypeError) as error:
        # TOML and JSON exceptions may include settings content.
        sys.exit(f"Noctalia settings conversion failed ({type(error).__name__})")
