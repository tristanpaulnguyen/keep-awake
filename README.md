# Keep Awake

A tiny native macOS menu bar app that stops your Mac from going to sleep.

The rule is simple: **if the coffee cup is in your menu bar, your Mac is staying awake.**

Keep Awake is a lightweight wrapper around the `caffeinate` command already
built into macOS. There are no accounts, analytics, background services,
subscriptions, or external dependencies.

## Features

- A small coffee cup in the menu bar while Keep Awake is active
- Prevents idle system sleep, display sleep, and disk sleep
- Runs indefinitely or for a selected amount of time
- Presets for 15 minutes, 30 minutes, and 1, 2, 4, or 8 hours
- Custom timers in minutes or hours
- Live countdown in the menu
- Automatically quits and allows sleep when the timer ends
- Uses macOS's built-in `caffeinate` utility
- Native Swift and AppKit, with no third-party libraries

## Install

You need macOS 13 or later and Apple's Command Line Tools.

```sh
xcode-select --install
git clone https://github.com/tristanpaulnguyen/keep-awake.git
cd keep-awake
./scripts/install.sh
```

The installer builds the app locally, places it in `~/Applications`, and
opens it.

Once installed, you can launch **Keep Awake** from Spotlight whenever you
need it.

## Use

1. Open Keep Awake.
2. Look for the coffee cup in the menu bar.
3. Click the cup to choose a timer or leave it running indefinitely.
4. Choose **Quit and Allow Sleep** when you are finished.

When a timer reaches zero, Keep Awake quits itself and releases the sleep
prevention assertion.

## Lid Closed

Keep Awake prevents normal idle sleep. It cannot override the forced sleep
that happens when a MacBook lid is closed.

Lid-closed use still works in Apple's normal clamshell mode when the Mac is
connected to power and an external display.

## Build

To build without installing:

```sh
./scripts/build.sh
```

The app will be created at `build/Keep Awake.app`.

## Uninstall

```sh
./scripts/uninstall.sh
```

Or quit the app and delete `Keep Awake.app` from your Applications folder.

## Privacy

Keep Awake does not use the network, collect data, or include analytics. The
complete app is one small Swift source file, and the installer compiles it on
your Mac.

## Licence

[MIT](LICENSE)
