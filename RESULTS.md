# awaken: results, as of 23 December 2026

Status: steps 1 to 5 of the [plan](PLAN.md) are done, except for the ⚠️ points below.

![The menu without a session, then during one](menu.png)

## Checked on this Mac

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
| ✅ | Rules and loop | 41 tests (`blood test`) |
| ✅ | French and English (23 December) | The menu opened in both, forced with `-AppleLanguages`, and in French by default on this French Mac. All 38 keyboard and mouse checks passed in French |
| ✅ | Move to English (23 December) | Every heading fits the menu. 37 of 38 replayed keyboard and mouse checks passed; the other one passed 3 times out of 3 when run again |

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
- **Battery at 10% or less:** the session stops with a beep, the eye carries a warning triangle and starting is disabled in the menu. The session does not resume by itself: once the Mac is plugged in, the warning stays until you have opened the menu, which says "Stopped by battery: start again". macOS tells the app when the battery changes; failing that, the app reads it every minute while it is low.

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
