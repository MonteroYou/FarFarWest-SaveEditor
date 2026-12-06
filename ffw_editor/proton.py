"""Locate Far Far West saves in Steam's Proton libraries."""
from __future__ import annotations

import os
import re
from pathlib import Path


SAVE_DIR = Path(
    "steamapps/compatdata/3124540/pfx/drive_c/users/steamuser/"
    "AppData/Local/FarFarWest/Saved/SaveGames"
)


def find_proton_save_dir() -> Path | None:
    home = Path.home()
    data_home = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share")
    steam_roots = (
        data_home / "Steam",
        home / ".steam/steam",
        home / ".steam/root",
        home / ".var/app/com.valvesoftware.Steam/data/Steam",
        home / ".var/app/com.valvesoftware.Steam/.local/share/Steam",
    )
    for steam_root in steam_roots:
        save_dir = steam_root / SAVE_DIR
        if save_dir.is_dir():
            return save_dir
        try:
            libraries = (steam_root / "steamapps/libraryfolders.vdf").read_text(
                encoding="utf-8-sig"
            )
        except (OSError, UnicodeError):
            continue
        for match in re.finditer(r'^\s*"path"[ \t]+"((?:\\.|[^"\\])*)"', libraries, re.MULTILINE):
            library_path = re.sub(r'\\([\\"])', r'\1', match.group(1))
            library = Path(library_path)
            if library.is_absolute() and (library / SAVE_DIR).is_dir():
                return library / SAVE_DIR
    return None
