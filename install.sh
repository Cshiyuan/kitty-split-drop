#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="KittySplit"
APP_PATH="$HOME/Applications/${APP_NAME}.app"
KITTY_CONF="$HOME/.config/kitty/kitty.conf"
APPLESCRIPT="$SCRIPT_DIR/${APP_NAME}.applescript"

info()  { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
ok()    { printf '\033[1;32m  OK\033[0m %s\n' "$1"; }
warn()  { printf '\033[1;33mWARN\033[0m %s\n' "$1"; }
err()   { printf '\033[1;31mERR\033[0m %s\n' "$1"; exit 1; }

# ── Pre-checks ──────────────────────────────────────────────

[[ "$(uname)" == "Darwin" ]] || err "macOS only."
[[ -d /Applications/kitty.app ]] || err "Kitty not found at /Applications/kitty.app"
[[ -f "$APPLESCRIPT" ]] || err "AppleScript source not found: $APPLESCRIPT"

# ── 1. Compile AppleScript → .app ───────────────────────────

info "Compiling ${APP_NAME}.app ..."
mkdir -p "$HOME/Applications"
osacompile -o "$APP_PATH" "$APPLESCRIPT"
ok "$APP_PATH"

# ── 2. Patch kitty.conf ─────────────────────────────────────

info "Checking kitty.conf ..."

if [[ ! -f "$KITTY_CONF" ]]; then
    mkdir -p "$(dirname "$KITTY_CONF")"
    touch "$KITTY_CONF"
    warn "Created empty $KITTY_CONF"
fi

patch_setting() {
    local key="$1" value="$2" file="$3"
    # Check if the setting is already active (uncommented)
    if grep -qE "^\s*${key}\s+" "$file"; then
        ok "$key already set"
    else
        printf '\n%s %s\n' "$key" "$value" >> "$file"
        ok "Added: $key $value"
    fi
}

patch_setting "allow_remote_control" "yes" "$KITTY_CONF"
patch_setting "listen_on" "unix:/tmp/kitty-socket" "$KITTY_CONF"

# Ensure splits is in enabled_layouts
if grep -qE '^\s*enabled_layouts\s+' "$KITTY_CONF"; then
    if grep -qE '^\s*enabled_layouts\s+.*splits' "$KITTY_CONF"; then
        ok "splits layout already enabled"
    elif grep -qE '^\s*enabled_layouts\s+.*\*' "$KITTY_CONF"; then
        ok "splits layout available via wildcard (*)"
    else
        # Prepend splits to existing layouts
        sed -i '' 's/^\(enabled_layouts\s\+\)/\1splits,/' "$KITTY_CONF"
        ok "Added splits to enabled_layouts"
    fi
else
    printf '\nenabled_layouts splits,*\n' >> "$KITTY_CONF"
    ok "Added: enabled_layouts splits,*"
fi

# ── Done ────────────────────────────────────────────────────

echo ""
info "Installation complete!"
echo ""
echo "  Next steps:"
echo "  1. Restart Kitty (listen_on requires restart)"
echo "  2. Drag ${APP_NAME}.app from ~/Applications to your Dock"
echo "  3. Drag any folder onto the Dock icon to split!"
echo ""
