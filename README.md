# awaken

Keeps your Mac awake for as long as you choose, from the menu bar. Written in [Blood](https://blood-lang.org).

<img src="menu.png" alt="The menu without a session, then during one" width="324">

- Ready-made durations, or your own in days, hours and minutes.
- Time left shown in the menu bar. Add time or stop early.
- The screen can turn off during a session, or stay on.
- Stops by itself when the battery drops to 10%.
- In French when macOS is in French, in English otherwise.

awaken does not keep the Mac awake with the lid closed.

## Install

You need a Mac with Apple Silicon and macOS 15 or newer. The app does not run on Windows or Linux.

1. Install Apple's command line tools, if they are missing:

   ```sh
   xcode-select --install
   ```

2. Install Blood 0.0.19:

   ```sh
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
   sh install.sh --version 0.0.19
   ```

3. Get the project, then build and install the app:

   ```sh
   gh repo clone skidlucas/awaken
   cd awaken
   ./macos/build-app.sh --install
   open ~/Applications/awaken.app
   ```

An eye appears in the menu bar. To have it back every time you log in, tick "Open at login" ("Lancer au démarrage") in the menu.

To update, run `git pull`, then `./macos/build-app.sh --install` and `open` again. Installing closes the running app, which ends its session.

`workspace.blood` pins the Blood version, because the language still changes without backward compatibility.

## Use

The menu opens on the hours field: type a duration, then press Return.

| Type | Get |
|---|---|
| `3` | 3 hours |
| `d3` | 3 days |
| `m30` | 30 minutes |
| `3h30` | 3 hours 30 |
| `d3h4m30` | 3 days 4 hours 30 |

`j` works like `d`, and the top row of an AZERTY keyboard types digits without Shift. A session lasts 30 days at most. With the menu open, `⌘S` stops the session and `⌘Q` quits the app.

## Uninstall

Untick "Open at login", quit the app, then:

```sh
rm -rf ~/Applications/awaken.app ~/Library/Application\ Support/awaken
```

## Develop

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
./macos/build-app.sh    # builds build/awaken.app without installing it
```

| Files | Role |
|---|---|
| `core/`: `session`, `duration`, `typing` | The rules: durations, typing, low battery |
| `core/`: `texts` | Everything the app shows, in English and in French |
| `core/`: `app`, `config` | The main loop and the saved setting |
| `core/`: `services` | What the app asks of the system |
| `macos/`: `menu_bar`, `power`, `battery`, `login`, `language` | How macOS answers |
| `macos/`: `macos` | The macOS functions called from Blood |

Declare any new macOS call in `macos/macos.blood` and in the `symbols` list of `macos/package.blood`.

[PLAN.md](PLAN.md) explains the original choices. [RESULTS.md](RESULTS.md) lists what has been checked and what has not.
