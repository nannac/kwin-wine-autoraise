#!/usr/bin/env bash
# Install (or upgrade) the kwin-wine-autoraise KWin script for the current user and enable it.
set -euo pipefail

ID=kwin-wine-autoraise
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG="$HERE/package"

die() { echo "error: $*" >&2; exit 1; }

command -v kpackagetool6 >/dev/null || die "kpackagetool6 not found. This needs KDE Plasma 6."
command -v kwriteconfig6 >/dev/null || die "kwriteconfig6 not found. This needs KDE Plasma 6."

kwin_reconfigure() {
    # Ask the running KWin to reload its config (and with it, which scripts are enabled).
    if command -v dbus-send >/dev/null; then
        dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
    elif command -v qdbus6 >/dev/null; then
        qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    fi
}

if kpackagetool6 --type KWin/Script --show "$ID" >/dev/null 2>&1; then
    echo "Upgrading $ID..."
    kpackagetool6 --type KWin/Script --upgrade "$PKG"
    # Turn the script off and on again so KWin loads the new version.
    # KWin applies a reconfigure after a short delay, so wait before turning it back on.
    kwriteconfig6 --file kwinrc --group Plugins --key "${ID}Enabled" false
    kwin_reconfigure
    sleep 1
else
    echo "Installing $ID..."
    kpackagetool6 --type KWin/Script --install "$PKG"
fi

kwriteconfig6 --file kwinrc --group Plugins --key "${ID}Enabled" true
kwin_reconfigure

echo "Done. $ID is installed and enabled."
echo "Settings: System Settings → Window Management → KWin Scripts → \"Wine game auto-raise\"."
