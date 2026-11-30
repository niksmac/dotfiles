#!/usr/bin/env bash
#
# Claude Code — link the global CLAUDE.md (rules for every project) into
# ~/.claude (or $CLAUDE_CONFIG_DIR), and merge claude/settings.json into
# its settings.json. Skills are linked by skills/install.sh.
#
# settings.json is merged, not linked: Claude Code rewrites the file itself
# (/model, /config, plugin toggles, approved permissions), which would
# replace a symlink. Keys set in claude/settings.json win; keys that exist
# only in the local file are kept. Arrays (e.g. permissions.deny) are
# replaced as a whole.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

mkdir -p "$CONFIG_DIR"

link_claude_md () {
    local src="$SCRIPT_DIR/CLAUDE.md" dst="$CONFIG_DIR/CLAUDE.md"

    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        echo "Already linked: CLAUDE.md"
        return
    fi

    # Keep a local CLAUDE.md that differs from the repo's instead of losing it.
    if [ -e "$dst" ] && ! [ -L "$dst" ] && ! cmp -s "$dst" "$src"; then
        mv "$dst" "$dst.backup"
        echo "Moved existing $dst to $dst.backup"
    fi

    rm -f "$dst"
    ln -s "$src" "$dst"
    echo "Linked: CLAUDE.md"
}

merge_settings () {
    local src="$SCRIPT_DIR/settings.json" dst="$CONFIG_DIR/settings.json" tmp

    if ! command -v jq >/dev/null 2>&1; then
        echo "Skipped settings.json: jq not found" >&2
        return
    fi

    if ! [ -e "$dst" ]; then
        cp "$src" "$dst"
        echo "Installed: settings.json"
        return
    fi

    if ! jq empty "$dst" >/dev/null 2>&1; then
        echo "Skipped settings.json: $dst isn't valid JSON" >&2
        return
    fi

    tmp="$(mktemp "$CONFIG_DIR/settings.json.XXXXXX")"
    jq -s '.[0] * .[1]' "$dst" "$src" > "$tmp"

    if [ "$(jq -S . "$tmp")" = "$(jq -S . "$dst")" ]; then
        rm -f "$tmp"
        echo "Already up to date: settings.json"
        return
    fi

    cp "$dst" "$dst.backup"
    mv "$tmp" "$dst"
    echo "Merged claude/settings.json into $dst (previous copy: $dst.backup)"
}

link_claude_md
merge_settings
