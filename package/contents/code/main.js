/*
 * kwin-wine-autoraise: restore a minimized Wine/Proton window when it switches
 * back to fullscreen.
 *
 * A Wine/Proton app under Wayland can't bring its own window back from minimized.
 * Minimizing a fullscreen Wine window turns fullscreen off. Some games switch
 * back to fullscreen when certain events happen, while the window is still
 * minimized. StarCraft II, for example, does this when a match is found and
 * starts loading. This script watches for that and restores and focuses the
 * window.
 *
 * It only reacts to window events (no polling) and works the same way however
 * the app was launched: Battle.net under Proton, Steam, Lutris, Heroic, Bottles, ...
 *
 * SPDX-License-Identifier: MIT
 */

const DEFAULT_IGNORE = "battle.net.exe, agent.exe, steam.exe, steamwebhelper.exe, explorer.exe";

let onlyClasses = [];
let ignoreClasses = [];
let debug = false;

function parseList(value) {
    return String(value)
        .toLowerCase()
        .split(",")
        .map(function (s) { return s.trim(); })
        .filter(function (s) { return s.length > 0; });
}

function loadConfig() {
    onlyClasses = parseList(readConfig("OnlyClasses", ""));
    ignoreClasses = parseList(readConfig("IgnoreClasses", DEFAULT_IGNORE));
    debug = String(readConfig("Debug", false)) === "true";
}

function log(msg) {
    if (debug) {
        print("kwin-wine-autoraise: " + msg);
    }
}

function windowClass(w) {
    return String(w.resourceClass || "").toLowerCase();
}

// Which windows to watch. By default: every Wine/Proton window (its class is the
// .exe name), except launchers. If "Only these window classes" is set, only those.
function isGame(w) {
    const cls = windowClass(w);
    if (!cls || ignoreClasses.indexOf(cls) >= 0) {
        return false;
    }
    if (onlyClasses.length > 0) {
        return onlyClasses.indexOf(cls) >= 0;
    }
    return cls.endsWith(".exe");
}

function hook(w) {
    if (!w || !w.normalWindow) {
        return;
    }
    w.fullScreenChanged.connect(function () {
        if (!isGame(w)) {
            return;
        }
        log(w.resourceClass + " fullscreen=" + w.fullScreen + " minimized=" + w.minimized);
        if (w.fullScreen && w.minimized) {
            print("kwin-wine-autoraise: restoring " + w.resourceClass);
            w.minimized = false;
            workspace.activeWindow = w;
        }
    });
}

// Settings are read once, when KWin loads the script.
loadConfig();
workspace.windowList().forEach(hook);
workspace.windowAdded.connect(hook);
