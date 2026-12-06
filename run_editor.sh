#!/bin/sh
set -eu

cd "$(dirname "$0")"

if ! command -v python3 >/dev/null 2>&1 ||
   ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))'; then
    echo "Install Python 3.10 or newer and run this launcher again." >&2
    exit 1
fi

if ! python3 -c 'import tkinter' 2>/dev/null; then
    echo "Install Tkinter for Python 3. On Ubuntu or Debian, install python3-tk." >&2
    exit 1
fi

if [ -z "${DISPLAY:-}" ]; then
    echo "Start the launcher from a graphical desktop session. On Steam Deck, switch to Desktop Mode." >&2
    exit 1
fi

python=python3
if ! "$python" -c 'from Crypto.Cipher import AES' 2>/dev/null; then
    python=.venv/bin/python
    if [ ! -x "$python" ] || ! "$python" -m pip --version >/dev/null 2>&1; then
        if ! python3 -m venv .venv; then
            echo "Could not create .venv. Use a writable editor folder and install Python's venv support (python3-venv on Ubuntu or Debian)." >&2
            exit 1
        fi
    fi
    if ! "$python" -c 'from Crypto.Cipher import AES' 2>/dev/null; then
        if ! "$python" -m pip install pycryptodome; then
            echo "Could not install pycryptodome. Check your internet connection and run the launcher again." >&2
            exit 1
        fi
    fi
fi

exec "$python" save_editor_gui.py
