# awaken: results, as of 23 December 2026

Status: steps 1 to 5 of the [plan](PLAN.md) are done, except for the ⚠️ points below.

![The menu without a session, then during one](menu.png)

## Windows

Built in WSL and run on one PC: Windows 11 Pro (build 26300), one 2560 × 1440 screen at 100%, no battery, dark theme, in French. The app ran without administrator rights. The effect was read in `powercfg /requests`.

**With real clicks and keys**, sent by a program while nobody was using the PC:

| | Point | Result |
|---|---|---|
| ✅ | Left and right click on the eye | The menu opens in front, on the hours, even right after a launch |
| ✅ | Typing, Tab, Backspace, arrows and Return | Same rules as on the Mac |
| ✅ | A click elsewhere, Escape | The menu closes, nothing starts |
| ✅ | Click on a ready-made duration | One request, for the system only |
| ✅ | "Keep screen on" during a session | One request more, for the screen. Gone when unticked. The setting is saved, and read again after a restart |
| ✅ | "Open at login", ticked then unticked | The registry value appears, then goes |
| ✅ | Windows key, "awaken", Enter, app not running | It starts and opens nothing |
| ✅ | The same while it runs, without and with a session | The menu opens in front and the next digit goes into the hours. Still a single process, and the session goes on. The menu also opens when the running app was started as administrator |
| ✅ | `Ctrl+S`, `Ctrl+Q`, "Quit" | Work. No icon is left behind after quitting |

**With messages sent straight to the window:**

| | Point | Result |
|---|---|---|
| ✅ | `3h30` then Return, then 30 minutes added | Still a single request |
| ✅ | End of a 1-minute session, with the real loop | Request there at 59.1 s, gone at 61.2 s |
| ✅ | 100 openings | 10 graphic objects and 5.0 MB from the 10th to the 100th, about 4 ms of CPU each |
| ✅ | Wake-up message | The request is asked for again, still a single one. No real sleep |
| ✅ | Message of the end of a Windows session, menu open | The icon goes |
| ✅ | Message of a restart of Explorer | The icon comes back. Explorer itself was not restarted |
| ✅ | A click on the eye while the menu is open | It closes and stays closed. Done on the arrow which stands for the hidden eye |
| ✅ | Switched off in the startup settings of Windows | The box is unticked and a click opens those settings. The "off" mark was written by hand |

**Other checks:**

| | Point | Result |
|---|---|---|
| ✅ | App killed during a session | Windows drops the request |
| ✅ | Installing twice, or over a shortcut made by hand with the same name | A single shortcut in the Start menu, with nothing left of the old one |
| ✅ | Icon | Windows gives the eye of `awaken.ico` for the app and for the shortcut |
| ✅ | CPU and memory | 0.0003% of one core when idle (1 minute), 0.001% in session (10 minutes, goal: under 0.1%). 4.7 MB of its own memory |
| ✅ | Size and dependencies | 0.6 MB, only libraries which come with Windows |
| ✅ | English, light theme, 150%, low battery | Seen in a throwaway variant which forces them |
| ✅ | Warning icon | Only drawn to a picture |

### Still to check on Windows

- ⚠️ **awaken keeps the PC awake for real.** Windows lists the request, but no sleep was awaited: another app was also keeping the PC awake.
- ⚠️ **Putting the PC to sleep by hand, then waking it** during a session.
- ⚠️ **Opening at a real login.**
- ⚠️ **Stopping at 10% battery.** Only tested with a fake battery.
- ⚠️ **Restarting Explorer, several screens, Windows 10, reaching the eye with the keyboard.**
- ⚠️ **The tools installed by `pacman`**, as the README says: the same versions were used from a separate folder.

### What differs from the Mac

- **The time left is in the tooltip:** Windows shows no text beside an icon.
- **The menu is a small window drawn by the app**, because a menu of Windows cannot hold fields. A screen reader does not read it.
- **The request has no end of its own:** the app releases it on time. Windows also drops it when the PC is put to sleep by hand, so the app asks again on waking.
- **The typing rules exist twice:** in `core/entry.blood`, with tests, and in `macos/menu_bar.blood`.
- **If Windows refuses to put the menu in front**, it is shown but gets no keys until it is clicked. Seen only when a program opened it without a click.

### How it is built

Blood gives the LLVM code, then `windows/build.sh` compiles and links it with the free MinGW-w64 libraries. Blood does not support this route itself, so a new version may break it. The other route needs Microsoft's own libraries.

## Checked on this Mac

These checks were made before the project was split into `core`, `macos` and `windows`. Since then, the Mac version has only been checked and translated to LLVM code from Linux, not linked or run.

The screen was locked: the menu was opened by a program and the keys were sent straight to the process. The effect was read in `pmset -g assertions`.

These checks ran on test variants built outside the project, from the same code plus what it takes to open the menu and draw it. Those throwaway tools contain Objective-C and Swift, the project does not. The installed app itself was only launched and left idle.

| | Point | Result |
|---|---|---|
| ✅ | Fields, Tab and Return, once the keys reach the app | 0 d / 2 h / 5 min gives a 7500 s request |
| ✅ | Top row digits of an AZERTY keyboard, without Shift | All ten keys give the right digit, like the numeric keypad |
| ✅ | Duration typed then Return, mouse over another line | The typed duration wins (before: the line under the mouse) |
| ✅ | Return after clicking a field | Starts (before: nothing, as macOS then sends Return to the field, not to the menu) |
| ✅ | "Open at login", ticked then unticked | macOS registers then removes the app |
| ✅ | Escape after typing, Return at zero | No request |
| ✅ | Adding 1 day | 93,899 s, still a single request |
| ✅ | "Start" button | Closes the menu and starts |
| ✅ | Arrows then Return on the lines, "Stop now", "Quit" | Work |
| ✅ | "Keep screen on" during a session | The request goes from `SystemSleep` to `DisplaySleep`, and the setting is saved |
| ✅ | End of a 1-minute session, with the real loop | At 60 s: request released, text cleared, app still open |
| ✅ | `kill -9` during a session | macOS drops the request |
| ✅ | Battery reading | 80%, plugged in, same as `pmset -g batt` |
| ✅ | CPU over a 10-minute session | 0.03% on average (goal: under 0.1%). Insomnia 0.1.0 at the same time: 41%, a bug its author fixed in 0.2.0 |
| ✅ | Memory during that measurement | 78 MB, against 249 MB for Insomnia |
| ✅ | Memory, about 10,600 redraws | Stable at 83 MB |
| ✅ | After the UX pass (23 December), old and new versions side by side for 1 minute | CPU when idle 0.002% and 0.001%; in session 0.044% and 0.042%. Own memory when idle 14.2 and 14.6 MB; in session 15.9 and 16.0 MB |
| ✅ | After opening the menu 80 times | 24.6 and 24.8 MB, stable from the 20th opening; about 55 ms of CPU per opening in both cases |
| ✅ | Rules and loop | 41 tests at the time (`blood test`), 62 with the Windows version |
| ✅ | Opening the app again while it runs | The menu opened 8 times out of 8 and took the keys, with and without a session. If the menu is already open, macOS keeps the request: the menu comes back once after it closes |
| ✅ | French and English (23 December) | The menu opened in both, forced with `-AppleLanguages`, and in French by default on this French Mac. All 38 keyboard and mouse checks passed in French |
| ✅ | Move to English (23 December) | Every heading fits the menu. 37 of 38 replayed keyboard and mouse checks passed; the other one passed 3 times out of 3 when run again |

## Moving to Blood 0.0.26 (29 December 2026)

No code change: only the pinned version moved. The `{ CONST }` pattern, whose meaning changed without an error, is not used anywhere.

| | Point | Result |
|---|---|---|
| ✅ | `blood check`, `blood lint`, `blood test` | Pass. 62 tests, the same 4 pieces of lint advice as before |
| ✅ | Mac: icon, menu, ready-made and typed durations, "Keep screen on", "Stop now", reopening, "Quit" | Work, driven by a program with the screen on |
| ✅ | Mac: end of a 1-minute session, `kill -9` during a session | The request goes |
| ✅ | Mac: old and new versions side by side | CPU when idle 0.003% for both (5 minutes). Own memory when idle 15.1 MB for both, 27.2 and 26.7 MB after the same 16 openings |
| ✅ | Windows: `windows/build.sh`, run on a Mac with LLVM 23.1.5 and MinGW-w64 14 | Builds, with the same Windows libraries. 0.7 MB instead of 0.6 |
| ✅ | Windows: running the app, built and installed on the PC with LLVM 23.1.5 | With real clicks and keys: the eye closed then open, menu, 30 minutes and `3h30`, "Keep screen on" ticked then unticked, "Stop now", `Ctrl+S`, "Quit" during a session, reopening from the Start menu with and without a session, starting from it when closed. `powercfg /requests` was right after each one. End of a 1-minute session: request there at 58.5 s, gone at 61.5 s |
| ✅ | Windows: old and new versions one after the other | CPU when idle 0.0005% and 0.0006% of one core (1 minute). Own memory when idle 4.0 MB for both, 5.0 and 5.1 MB after 40 openings, done with messages. When alternated, 23 to 25 million processor cycles per opening for both |

## To check by hand

- ✅ **awaken keeps the Mac awake**: on 23 December, screen locked and off, with awaken alone asking to stay awake from 8:24 to 8:40 (sleep set to 1 minute, `SleepDisabled` at 0), the log shows no sleep. There was no control run without awaken.
- ✅ **Real keyboard in the fields**: confirmed on 23 December, no need for plan B.
- ✅ **⌘Q and ⌘S with the menu open**: confirmed on 23 December.
- ⚠️ **Opening at a real login.** macOS has registered the setting; the next login is still to be seen.
- ⚠️ **Stopping at 10% battery for real.** Only tested with a fake battery. The macOS notification on plugging in could not be triggered either.
- ⚠️ **Putting the Mac to sleep by hand, then waking it.** Only the rules are tested. The text can be up to a minute late on waking.

## Differences from the plan

- **`pkg/objc` is not used.** `blood check` refuses that module as an external dependency. The functions it would give are declared in `macos.blood`. There is still no Objective-C file.
- **`Start` and `Extend` are a single event, `Add`**: it starts a session, or lengthens the current one.
- **`MenuBar.render` is split into `set_title` and `set_menu`**, and `view` into `title` and `menu_view`, so the menu is not rebuilt every minute.
- **No main thread check at startup**: the trial showed that Blood always starts there.
- **Beyond 30 days in total**, an addition is cut down to 30 days. The button says so while typing, and a beep signals a shortened addition.
- **Battery at 10% or less:** the session stops with a beep, the eye closes under an empty battery and starting is disabled in the menu. The session does not resume by itself: once the Mac is plugged in, the warning stays until you have opened the menu, which says "Stopped by battery: start again". macOS tells the app when the battery changes; failing that, the app reads it every minute while it is low.

## Blood 0.0.19 pitfalls

- A struct passed by value to C must be declared `move`, otherwise C receives garbage, without a warning.
- Without a link to a `blood_objc_try_*` symbol, the binary has no `__objc_imageinfo` section and macOS refuses every method.
- A method that can answer `nil` must return `Option<Obj>`, otherwise the app stops.

## Typing

The menu opens on the hours. Everything typed is read as one sequence, in `typing.blood`:

| Typed | Understood |
|---|---|
| `3` | 3h |
| `d3`, `j3` | 3 days |
| `h4`, `m30`, `d3h4m30` | 4h, 30m, 3d 4h 30m |
| `3h`, `3h30`, `30m`, `2j4h`, `2d4` | 3h, 3h 30m, 30m, 2d 4h, 2d 4h |
| `3m30` | 3h 30m: the first number is hours, the letter goes with the number after it |

The button repeats the duration as understood. To correct a duration already shown, typing `2h30` again replaces the hours then the minutes, and `4` alone only changes the hours. A typed duration wins over the line under the mouse, but Return runs the line chosen with the arrows. The duration then stays in the fields, so an option can be ticked from the keyboard; typing anything else starts over.
