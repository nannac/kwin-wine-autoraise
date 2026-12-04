# kwin-wine-autoraise

A KWin script for KDE Plasma 6 / Wayland that restores a minimized Wine/Proton window when a fullscreen trigger event happens, e.g. a game that is minimized while in queue will maximize when the game is found.

## How it works

Under Wayland, an app can't un-minimize its own window, and Wine games generally don't ask the compositor to do it for them. Two things do happen, though. This script watches for a minimized window that switches to fullscreen, and restores and focuses it.

- **Event-driven.** It reacts to KWin window events and does no polling.
- **Works with any launcher.** Games under Proton, Steam, Lutris, Heroic, Bottles and others all look the same to KWin.
- **Doesn't depend on a game.** By default it watches every Wine/Proton window (window class ending in `.exe`), except launchers such as `battle.net.exe` and `steam.exe`. You can limit it to particular windows or add native windows in the settings.

## Requirements

- KDE Plasma 6 (KWin). Tested on Wayland. It should also work on X11, but that hasn't been tested.
- `kpackagetool6` and `kwriteconfig6`, which come with Plasma.

## Install

**From a release:** download `kwin-wine-autoraise-<version>.kwinscript` from [Releases](../../releases). Then go to **System Settings → Window Management → KWin Scripts → Install from File…**, choose the file, and tick **Wine game auto-raise**.

**From source:**

```sh
git clone https://github.com/nannac/kwin-wine-autoraise.git
cd kwin-wine-autoraise
./install.sh
```

`install.sh` installs the script for your user, or upgrades it if it's already installed, and enables it. No root needed.

## Uninstall

```sh
./uninstall.sh
```

Or untick the script in System Settings and remove it there.

## Settings

Open **System Settings → Window Management → KWin Scripts**, then click the settings icon next to **Wine game auto-raise**:

- **Only these window classes:** a comma-separated list such as `sc2_x64.exe`. If empty, every Wine/Proton (`.exe`) window is watched. You can also list non-Wine classes here, for example a native game.
- **Ignore these window classes:** launchers and helpers that should never be raised.
- **Log fullscreen changes:** writes every fullscreen change of a watched window to the journal.

KWin reads the settings when it loads the script. After changing them, untick the script, click **Apply**, then tick it again and click **Apply**. Logging out and back in also works.

To find a window's class, enable logging and run `journalctl --user -f | grep kwin-wine-autoraise`. You can also open the window's menu (Alt+F3) and choose **More Actions → Configure Special Window Settings…**, which shows it under "Window class".

## Testing a game

1. Enable **Log fullscreen changes** and reload the script (see [Settings](#settings)).
2. Run `journalctl --user -f | grep kwin-wine-autoraise`.
3. Minimize the game and trigger the event, such as a match being found.
4. If you see `fullscreen=true minimized=true` followed by `restoring …`, the game is supported for that event.
   If no line shows up while the game is minimized, that game doesn't signal the event in a way KWin can see.

## Known limitations

- It only reacts when the window switches to fullscreen. A game that stays windowed, or doesn't change anything while minimized, won't be restored.
- Any watched window that switches to fullscreen while minimized will be raised, whatever the reason. If that's unwanted for an app, add it to the ignore list or use **Only these window classes**.

## Building a release package

```sh
./build.sh   # creates dist/kwin-wine-autoraise-<version>.kwinscript
```

Pushing a tag such as `v1.0.0` makes the GitHub Actions workflow build the package and attach it to a GitHub release. Bump `Version` in `package/metadata.json` first.

## License

[MIT](LICENSE)
