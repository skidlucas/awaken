# awaken

Keeps your Mac or your Windows PC awake for as long as you choose, from the menu bar or the notification area. Written in [Blood](https://blood-lang.org).

On a Mac:

<img src="menu.png" alt="The Mac menu in English: 3 hours 30 typed without a session, then 30 minutes typed during one" width="560">

On Windows:

<img src="menu-windows.png" alt="The Windows menu in English: 3 hours 30 typed without a session, then 30 minutes typed during one" width="596">

- Ready-made durations, or your own in days, hours and minutes.
- Time left shown in the menu bar on a Mac, and when the mouse is over the icon on Windows. Add time or stop early.
- The screen can turn off during a session, or stay on.
- Stops by itself when the battery drops to 10%.
- In French when the system is in French, in English otherwise.

awaken does not keep the computer awake with the lid closed.

It was built and tested with Blood 0.0.26. The language still changes without backward compatibility, so nothing guarantees that it works with the current version.

## Install on a Mac

You need a Mac with Apple Silicon and macOS 15 or newer.

1. Install Apple's command line tools, if they are missing:

   ```sh
   xcode-select --install
   ```

2. Install Blood 0.0.26:

   ```sh
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
   sh install.sh --version 0.0.26
   ```

3. Get the project, then build and install the app:

   ```sh
   git clone https://github.com/skidlucas/awaken.git
   cd awaken
   ./macos/build-app.sh --install
   open ~/Applications/awaken.app
   ```

An eye appears in the menu bar. To have it back every time you log in, tick "Open at login" ("Lancer au démarrage") in the menu.

To find the app, search for "awaken" in Spotlight or Raycast. Opening it again while it runs opens its menu.

To update, run `git pull`, then `./macos/build-app.sh --install` and `open` again. Installing closes the running app, which ends its session.

## Install on Windows

You need 64-bit Windows 10 or 11 (only 11 was tested), a processor with AVX2, and WSL to build the app. Nothing has to be installed on Windows itself.

1. In WSL, install Blood 0.0.26 as above, then the tools which turn its code into a Windows program. On Ubuntu 24.04 or newer:

   ```sh
   sudo apt install clang lld llvm mingw-w64-x86-64-dev
   ```

   On Arch Linux:

   ```sh
   sudo pacman -S clang lld llvm mingw-w64-crt
   ```

2. Get the project, build it and install it:

   ```sh
   git clone https://github.com/skidlucas/awaken.git
   cd awaken
   ./windows/build.sh --install
   ```

3. Press the Windows key, type "awaken" and press Enter. Opening it again while it runs opens its menu.

The app is not signed by a publisher Windows knows, so Smart App Control or an antivirus may block it.

Windows 11 hides new icons behind the arrow `^`: drag the eye next to the clock to always see it. To have it back every time you log in, tick "Open at login" in the menu.

To update, run `git pull`, then `./windows/build.sh --install` and step 3 again. Installing closes the running app, which ends its session.

## Use

The menu opens on the hours field: type a duration, then press Return.

| Type | Get |
|---|---|
| `3` | 3 hours |
| `d3` | 3 days |
| `m30` | 30 minutes |
| `3h30` | 3 hours 30 |
| `d3h4m30` | 3 days 4 hours 30 |

`j` works like `d`, and the top row of an AZERTY keyboard types digits without Shift. A session lasts 30 days at most. With the menu open, `⌘S` stops the session and `⌘Q` quits the app (`Ctrl+S` and `Ctrl+Q` on Windows).

## Uninstall

Untick "Open at login" and quit the app. On Windows, delete `%LOCALAPPDATA%\Programs\awaken`, `%APPDATA%\awaken` and the shortcut `%APPDATA%\Microsoft\Windows\Start Menu\Programs\awaken.lnk`. On a Mac:

```sh
rm -rf ~/Applications/awaken.app ~/Library/Application\ Support/awaken
```

## Develop

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
./macos/build-app.sh    # on a Mac: builds build/macos.noindex/awaken.app without installing it
./windows/build.sh      # on Linux or WSL: builds build/awaken.exe
```

`workspace.blood` pins the Blood version.

`windows/build.sh` looks for the MinGW-w64 libraries in the folder named by `MINGW_LIB`, then where the packages above put them. To use tools you unpacked yourself, set `AWAKEN_TOOLS` to a folder holding `bin/` and `mingw/lib/` (by default `~/.local/share/awaken-tools`).

| Files | Role |
|---|---|
| `core/`: `session`, `duration`, `typing` | The rules: durations, typing, low battery |
| `core/`: `entry` | The fields and lines of a menu the app draws itself, used on Windows |
| `core/`: `texts` | Everything the app shows, in English and in French |
| `core/`: `app`, `config` | The main loop and the saved setting |
| `core/`: `services` | What the app asks of the system |
| `macos/`: `menu_bar`, `power`, `battery`, `login`, `language` | How macOS answers |
| `macos/`: `macos` | The macOS functions called from Blood |
| `windows/`: `menu`, `tray`, `power`, `battery`, `login`, `language` | How Windows answers |
| `windows/`: `layout`, `painter`, `canvas`, `eye`, `theme` | What the menu and the icon look like on Windows |
| `windows/`: `win32` | The Windows functions called from Blood |

`icon.svg` is the source of `macos/awaken.icns` and `windows/awaken.ico`: export both again after changing it. The Windows one leaves out the empty margin.

The eye next to the clock is another drawing, with one state each for no session, a session, and a low battery. The Mac reads `macos/bar/*.svg`; `windows/eye.blood` holds the same shapes as numbers: change both together.

Declare any new macOS call in `macos/macos.blood` and in the `symbols` list of `macos/package.blood`, and any new Windows call in `windows/win32.blood` and `windows/package.blood`.

## License

[MIT](LICENSE)
