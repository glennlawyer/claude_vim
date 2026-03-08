#!/usr/bin/env bash
# install.sh
# Installs claude-vim plugin files and the `cld` command.
# Safe to run multiple times — idempotent.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_VIM="$SCRIPT_DIR/vim"
USER_VIM="$HOME/.vim"
# LOCAL_BIN="$HOME/.local/bin"

# ── Vim plugin files ──────────────────────────────────────────────────────────
cp "$PACKAGE_VIM/plugin/claude.vim"   "$USER_VIM/modules/"
cp "$PACKAGE_VIM/ftdetect/cld.vim"    "$USER_VIM/ftdetect/"
cp "$PACKAGE_VIM/ftplugin/cld.vim"    "$USER_VIM/ftplugin/"
cp "$PACKAGE_VIM/syntax/cld.vim"      "$USER_VIM/syntax/"

echo "Vim plugin files installed to $USER_VIM."

# ── cld command ───────────────────────────────────────────────────────────────
# mkdir -p "$LOCAL_BIN"
# ln -sf "$SCRIPT_DIR/scripts/cld" "$LOCAL_BIN/cld"

# echo "cld command linked to $LOCAL_BIN/cld."
# echo "(Make sure $LOCAL_BIN is in your PATH.)"

echo ""
echo "Next steps:"
echo "  1. Run: cld my-prompt.cld"
echo "     This opens a tmux session with Claude on the left and Vim on the right."
echo "  2. Use <Leader>cs (visual), <Leader>cb (buffer), <Leader>cf/<Leader>cr to interact with Claude."
