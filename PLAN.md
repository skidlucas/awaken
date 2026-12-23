# awaken: keep the Mac awake for a chosen time, 100% in Blood

*Version 4 of the plan: every question is settled. Written before the code; [RESULTS.md](RESULTS.md) lists what changed since.*

## What changed since the first version

- **Name:** awaken, lowercase, in `~/personal/awaken`, a local git repository.
- **All in Blood,** without any Objective-C file. See design choice 2.
- **A real macOS menu,** instead of Insomnia's panel.
- **Free duration:** three fields, days, hours and minutes, right in the menu (mockup B).
- **Adding time:** the same three fields with an "Add" button, instead of "+ 30 min" and "+ 1 h".
- **Approved:** stopping at 10% battery, opening at login later, a screen that turns off by default.

## Goal

A small menu bar app: choose a duration, the Mac does not go to sleep, the time left is visible, and everything goes back to normal at the end.

- **Version 1:** lid open, no admin rights. That is 90% of the use.
- **Version 2:** lid closed. Allowed for in the design, written only once version 1 is approved.

The point is to learn Blood and to own the tool. It is not about saving CPU: Insomnia's problem was already fixed by its author (PR 111, released before 0.2.0).

## What version 1 does

| Keeps | Drops |
|---|---|
| Ready-made durations (30 min, 1 h, 2 h, 4 h) and a free one in days, hours and minutes | Pausing apps, muting the sound, locking the screen |
| Icon and time left, updated every minute | iPhone hotspot |
| Adding a free duration, stopping before the end | Restarting agents in tmux |
| Letting the screen turn off or not | Rules for Docker and browsers |
| Stopping by itself on a low battery | The 4 display styles and the sounds |

## The menu

```
Without a session                   During a session
┌──────────────────────────────┐    ┌──────────────────────────────┐
│ [ 0 ]     [ 0 ]     [ 0 ]    │    │ Awake until Thursday 18:05   │
│ days      hours     minutes  │    │ ──────────────────────────── │
│ [          Start           ] │    │ [ 0 ]     [ 0 ]     [ 0 ]    │
│ ──────────────────────────── │    │ days      hours     minutes  │
│ 30 minutes                   │    │ [           Add            ] │
│ 1 hour                       │    │ ──────────────────────────── │
│ 2 hours                      │    │ Stop now                     │
│ 4 hours                      │    │ ──────────────────────────── │
│ ──────────────────────────── │    │ ✓ Keep screen on             │
│ Keep screen on               │    │ Quit                      ⌘Q │
│ Quit                      ⌘Q │    └──────────────────────────────┘
└──────────────────────────────┘
```

Return submits the fields. They go back to 0 every time the menu opens.

## Call stack

`[Blood]` already exists, `[to write]` is ours and in Blood, `[macOS]` is a system function called straight from Blood.

### Version 1

```
awaken.main                                             [to write]
  objc.require_main_thread()                            [Blood, pkg/objc]
  Config.load()                                         [to write]
    std.sys.Fs.read_text(config.json)                   [Blood]
    std.json.decode<Config>                             [Blood]
  MenuBar.open()                                        [to write]
    NSApplication, without a Dock icon                  [macOS]
    NSStatusBar.statusItemWithLength                    [macOS]
    objc.allocate_class("AwakenTarget")                 [Blood, pkg/objc]
      adds the pick: method, called on a click          [to write]
      pick: notes the number of the clicked line or button
    DurationRow.new()                                   [to write]
      NSMenuItem.setView                                [macOS]
        3 NSTextField + 1 NSButton                      [macOS]
  loop
    session.next_wake(state, now)                       [to write, pure logic]
      no session: no wake-up planned
      session: next minute or end time
    MenuBar.next_event(next_wake)                       [to write]
      NSApplication.nextEventMatchingMask               [macOS]
        waits for a click or the deadline, without spinning
      "Start" or "Add" button
        DurationRow.read()                              [to write]
        duration.to_minutes(days, hours, minutes)       [to write, pure logic]
        returns Start or Extend depending on the session
    std.sys.Clock.wall()                                [Blood]
    Battery.read()                                      [to write]
      IOPSCopyPowerSourcesInfo                          [macOS]
    session.step(state, event, now, battery)            [to write, pure logic]
      returns the list of actions to take
    apply(actions)                                      [to write]
      Power.hold(seconds, keep_screen)                  [to write]
        IOPMAssertionCreateWithDescription + timeout    [macOS]
      Power.extend(hold, seconds)                       [to write]
        IOPMAssertionSetProperty, new timeout           [macOS]
      Power.release(hold)                               [to write]
        IOPMAssertionRelease                            [macOS]
      Config.save()                                     [to write]
    MenuBar.render(session.view(state, now))            [to write]
      only redraws when the text or the menu changed
```

### Version 2 (lid closed), for the record

```
session.step(Start { lid: true })
  LidPower.hold(until)                                  [to write]
    Journal.write(until, pid)       before any change
    sudo -n pmset -a disablesleep 1                     [macOS]
  LidPower.release()
    sudo -n pmset -a disablesleep 0                     [macOS]
    Journal.clear()

launchd, every minute
  awaken-guard                                          [to write]
    Journal.read()
    deadline passed, app crashed or low battery
      sudo -n pmset -a disablesleep 0                   [macOS]
      Journal.clear()
```

## Contracts

Indicative signatures, to be adjusted with `blood check`.

```blood
// session.blood: pure logic, testable without a Mac
pub enum Event {
    Start { minutes: u32 },
    Extend { minutes: u32 },
    Stop,
    ToggleScreen,
    Tick,
    Quit,
}

pub enum Action {
    Hold { seconds: u64, keep_screen: bool },
    ExtendHold { seconds: u64 },      // total time left, not the time added
    Release,
    SaveConfig,
    Exit,
}

pub fn step(mut s: State, ev: Event, now: std.time.Timestamp, battery: Battery) -> Vec<Action>
pub fn next_wake(s: State, now: std.time.Timestamp) -> Option<std.time.Duration>
pub fn view(s: State, now: std.time.Timestamp) -> View   // title, icon, menu lines

// duration.blood: pure logic
pub fn to_minutes(days: u32, hours: u32, minutes: u32) -> u32 fails { DurationError }   // refuses 0 and more than 30 days
pub fn label(remaining: std.time.Duration) -> str                      // "45m", "3h 20m", "2d 4h"

// The three ways into the system: a real version, and a fake one for the tests
pub service Power {
    fn hold(seconds: u64, keep_screen: bool) -> Hold fails { PowerError };
    fn extend(h: Hold, seconds: u64) fails { PowerError };
    fn release(h: Hold) fails { PowerError };
}

pub service BatteryHost {
    fn read() -> Battery;            // percentage, on battery or plugged in
}

pub service MenuBar {
    fn open() fails { BarError };
    fn render(v: View);
    fn next_event(timeout: Option<std.time.Duration>) -> Event; // also reads the three fields
}
```

## Design choices

1. **A standard macOS menu, without Blood's graphics module (`pkg/ui`).** Insomnia opens a panel; here it would be a real menu, like Wi-Fi or sound. No GPU window open all the time, and the whole menu works from the keyboard.
2. **All in Blood, without any Objective-C file.** The first version of the plan wrongly ruled this out. Blood can call a macOS method from a simple declaration (`@objc("setTitle:") fn set_title(...)`), and `pkg/objc` can create the class that receives the clicks. Sleep and battery go through ordinary C functions. And the goal is to learn Blood.
   - **The price:** Blood does not check that our declarations match the real macOS methods. A type mistake crashes the app instead of being reported at compile time. So all these declarations stay in a single file, `macos.blood`.
   - **Plan B:** a small Objective-C file, only for what would be blocked, and only after discussing it.
3. **Asking macOS directly to stay awake rather than running `caffeinate`.** No extra process, and two safeguards: macOS cancels the request if the app stops, and it expires by itself at the end time.
4. **The end time is a real time, not a counter.** If the Mac is put to sleep by hand, the time left is right on waking.
5. **Adding time moves the deadline of the current request** instead of creating a second one. That is what Insomnia does: it is shorter, and there is never a gap.
6. **The same line of three fields starts a session and adds time.** Only the button changes. The time left cannot exceed 30 days in total, to guard against typing mistakes. Beyond a day it reads `2d 4h`.
   - **Plan B:** if typing works badly inside the menu, the same fields move to a small window (mockup A).

## Performance

- **Without a session:** no planned wake-up, so 0% CPU expected.
- **With a session:** one wake-up per minute, one battery reading, one redraw if the text changes. No animation: that is what cost Insomnia 46% of a core.
- **Goal:** under 0.1% CPU on average over a 10-minute session. Insomnia's documentation claims 0.85% since its fix.

## Steps

1. **A trial that decides the rest, 100% in Blood.** Install Blood on the Mac (in `~/.blood`), compile a minimal program, check that it runs on the main thread, then show an icon whose text changes and a menu that reacts to clicks, with a field that accepts typing. Stop there to show the result, whether it works or not.
2. **Session logic**, with its tests: start, added time, end, low battery, waking after a manual sleep, converting and displaying durations.
3. **System access:** menu, staying awake, battery.
4. **Packaging as an `.app`** with a small script, as I found no tool for that in Blood. Local signature, installed in `~/Applications`.
5. **Checks on the Mac**, without an active Insomnia session. To be stopped first: `SleepDisabled` is currently 1, so the Mac would not sleep in any case.
   - `pmset -g assertions` shows the request during the session, and no longer after it;
   - same thing after a `kill -9` of the app;
   - the screen option does change the kind of request;
   - CPU and memory compared with Insomnia over 10 minutes.
6. **Decision:** replace Insomnia or not, then start version 2.

## Risks

- ⚠️ **Nothing has been compiled with Blood yet**, on the PC or on the Mac. That is what step 1 is for.
- ⚠️ **No example of a macOS menu in pure Blood.** In Blood's repository, I only saw these direct calls on basic objects, in the `pkg/objc` tests; its own interface uses Objective-C files. Judging by its source, the compiler accepts the types we need, but only the step 1 trial will prove it.
- ⚠️ **Typing in a field placed in a menu is sometimes unreliable on macOS.** Tested in step 1, with the small window as a fallback.
- ⚠️ **Blood changes often** (v0.0.19, no compatibility promised). The version used is pinned.
- ⚠️ **To check in step 1:** that the Blood program does start on the main thread, which the macOS interface requires.
- ⚠️ **Version 2:** a closed Mac that stays awake can heat up in a bag. It takes an admin password at install time, a rule limited to two exact commands, and the guard program. Insomnia and awaken must not manage this setting at the same time.

## Open questions

None. Last answer: "+ 30 min" and "+ 1 h" are removed, the three fields are enough.
