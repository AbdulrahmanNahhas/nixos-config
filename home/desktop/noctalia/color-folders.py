import os
import re
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile


def write_changed(path, content):
    if path.exists() and path.read_text() == content:
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as output:
        output.write(content)
    os.replace(output.name, path)
    return True


source = Path(sys.argv[1])
accent = "#" + sys.argv[2].removeprefix("#")
if not re.fullmatch(r"#[0-9a-fA-F]{6}", accent):
    sys.exit("Expected a six-digit Noctalia accent")

data_home = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
theme = data_home / "icons/Shadow-Colloid"
highlight = re.compile(
    r"(\.ColorScheme-Highlight\s*\{[^}]*?\bcolor:\s*)#[0-9a-fA-F]{6}\b"
)
outline = re.compile(r"(\.ColorScheme-Text\s*\{[^}]*?\bcolor:\s*)#[0-9a-fA-F]{6}\b")
changed = write_changed(theme / "index.theme", (source / "index.theme").read_text())

for icon in (source / "places").glob("*/*.svg"):
    color_rule = highlight
    if icon.parent.name in {"16", "22", "24"} and icon.name.startswith("folder"):
        color_rule = outline
    colored, matches = color_rule.subn(r"\g<1>" + accent, icon.read_text())
    if matches and write_changed(theme / icon.relative_to(source), colored):
        changed = True

# Expose the recolored files to lookups at scale 2 as well.
scaled = theme / "places@2x"
if not scaled.is_symlink() and (theme / "places").exists():
    scaled.symlink_to("places", target_is_directory=True)
    changed = True

if changed:
    os.utime(theme, None)
