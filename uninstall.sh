#!/usr/bin/env bash
# Disable and remove the kwin-wine-autoraise KWin script for the current user.
set -euo pipefail

ID=kwin-wine-autoraise

kwriteconfig6 --file kwinrc --group Plugins --key "${ID}Enabled" --delete

# Unload it from the running KWin now. KWin's own reconfigure runs after a short
# delay and can't unload a script whose files are already gone.
if command -v dbus-send >/dev/null; then
    dbus-send --session --type=method_call --dest=org.kde.KWin /Scripting \
        org.kde.kwin.Scripting.unloadScript "string:$ID" 2>/dev/null || true
    dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
elif command -v qdbus6 >/dev/null; then
    qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$ID" >/dev/null 2>&1 || true
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi
sleep 1

kpackagetool6 --type KWin/Script --remove "$ID" >/dev/null 2>&1 || true
DIR="${XDG_DATA_HOME:-$HOME/.local/share}/kwin/scripts/$ID"
if [[ -e "$DIR" ]]; then
    echo "error: $DIR is still there; remove it by hand." >&2
    exit 1
fi

# Settings saved from the configuration dialog, if any.
kwriteconfig6 --file kwinrc --group "Script-$ID" --key OnlyClasses --delete 2>/dev/null || true
kwriteconfig6 --file kwinrc --group "Script-$ID" --key IgnoreClasses --delete 2>/dev/null || true
kwriteconfig6 --file kwinrc --group "Script-$ID" --key Debug --delete 2>/dev/null || true

echo "$ID removed."
