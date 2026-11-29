<p align="center">
  <img src="Resources/Brand/AppIcon-Default.png" width="160" alt="Odadding app icon, a pink frosted donut">
</p>

<h1 align="center">Odadding</h1>

<p align="center">
  A personal fork of <a href="https://github.com/vorssaint/vorssaint-utils">Vorssaint</a>: one menu bar icon doing the job of a dozen Mac utilities, tuned to how I use my Mac.
</p>

<p align="center">
  <a href="#whats-different-from-vorssaint">What's different</a> ·
  <a href="#build-and-install">Build and install</a> ·
  <a href="#everything-else-it-does">Features</a> ·
  <a href="#privacy-and-network">Privacy</a> ·
  <a href="#license-and-credits">License</a>
</p>

> **Unofficial fork.** Odadding is not made, endorsed or supported by the Vorssaint project. Please don't report Odadding problems to Vorssaint; open an issue here instead.

## What's different from Vorssaint

### New features

- **Keyboard haptics.** The Force Touch trackpad taps back as you type. Pick Light, Medium or Strong, and tap on every key, only Return/Delete/Space/Tab/Esc, only shortcuts with ⌘ ⌃ ⌥, or Caps Lock on and off. You feel it while a finger or palm rests on the trackpad.
- **Scroll direction per device.** Every connected mouse and trackpad is listed, and each can follow macOS or be pinned to Natural or Standard scrolling.
- **Appearance page.** Theme, Liquid Glass, an accent color for the whole app (presets or any custom color) and a color for the menu bar icon, all on one Settings page.
- **Windows-style switcher.** Optional Alt-Tab look with the app icon and window title above each thumbnail, plus an optional peek that dims the screen and shows the highlighted window in place.

### Changed

- **New look.** Donut app icon and a hand-drawn odading menu bar icon.
- **Cleaner menu bar panel.** No brand mark at the top, and Keep Awake options and icon picking moved to Settings.
- **One-row sound controls.** Volume slider and device picker share one row for Output and Microphone.
- **Faster Quit on close.** An app quits about half a second after ⌘W or the red button, instead of over a second and a half.
- **Trimmed Settings.** No About, What's New or Support pages, and no feature bundles on the Features page.
- **Updates.** The in-app update check looks at this repository's releases, never at Vorssaint's.

Names, bundle ID and code identifiers inside the source still say Vorssaint; only what you see in the app says Odadding.

## Build and install

You need an Apple Silicon Mac on macOS 14 Sonoma or newer, with the Xcode Command Line Tools (`xcode-select --install`). Full Xcode is not required.

```sh
git clone https://github.com/galihpd/odadding.git
cd odadding
./build.sh --install
```

This builds a release copy, signs it and installs `/Applications/Odadding.app`. Without an Apple Developer ID, the first build creates a free local signing identity (`Vorssaint Utils Signing`, in its own keychain), so macOS keeps your Accessibility and Screen Recording permissions across rebuilds.

Other useful commands:

```sh
./build.sh --test           # run the test suite
./build.sh --dev --install  # separate Developer variant that lives next to the main app
./Tools/uninstall.sh        # remove the app with its settings and permissions
```

After installing, pick features in **Settings › Features**. Each one asks only for the permissions it needs; see [the permissions guide](docs/PERMISSIONS.md).

## Everything else it does

Everything below comes from Vorssaint and works the same in Odadding.

### Sound

- **Volume mixer.** Set volume per app, boost quiet audio past 100%, and pin or reorder favorites. No audio driver required.
- **Per app output.** Play music through speakers while a call uses your headset.
- **Output switcher.** Switch audio outputs with a shortcut and lower the volume when headphones disconnect.
- **Microphone tools.** Choose a preferred input and adjust its level on supported devices. One shortcut turns on Mic Mute, which tries to engage every available mute switch and set each adjustable input volume to zero. The menu bar indicator shows when Mic Mute is on. A warning appears if a microphone’s controls cannot confirm mute. Siri and some apps may still hear you even when those controls report mute.
- **Music app blocker.** Prevent unwanted Music launches after detected playback-button presses. Requires Accessibility.

### Know what your Mac is doing

- **System monitor.** CPU, GPU, memory, temperatures, battery health and power use, with history graphs and a view of energy-hungry apps.
- **Fan Control (beta).** Set manual fan speeds or temperature curves and monitor live RPM.
- **Menu bar readouts.** Put your chosen readings, usage bars, battery time or fan speed directly in the menu bar.
- **Network.** See live traffic, session totals and your local IP address, or run a speed test.
- **Alerts.** Get notified about sustained CPU load, high temperatures, memory pressure, low disk space or low battery.

### Windows and the Dock

- **App switcher.** Switch between apps and windows with live previews, search and display filters. A simpler mode works without screen capture.
- **Window layout.** Snap windows into layouts, move them between displays and restore earlier positions using shortcuts, screen edges or modifier-drag gestures.
- **Dock Preview.** Hover over Dock icons to preview windows across desktops. Switch, close, move or snap them from the preview.
- **Dock clicks.** Click an active app's Dock icon to minimize, hide or cycle through its windows.
- **Maximize windows.** Use the green button to fill the screen without creating another Space.
- **Fixed Space order.** Keep Spaces in the order you set instead of rearranging them by recent use. Turning it off restores your previous setting.
- **Quit on close.** Quit selected apps when their last window closes.
- **Quit and close protection.** Prevent accidental ⌘Q or ⌘W with a hold, double press or extra modifier, per app.

### Keyboard and mouse

- **Text snippets.** Expand short triggers into text with clipboard, date and time variables, or insert snippets from a searchable menu.
- **Smooth scrolling.** Give your mouse wheel a fluid glide with adjustable speed and response.
- **Pointer acceleration.** Disable mouse acceleration and restore your previous setting when turned off.
- **Linear scrolling.** Make every mouse wheel notch scroll the same number of lines, however fast the wheel spins.
- **Focus follows mouse.** Bring the window under the pointer forward after an adjustable pause.
- **Scroll direction.** Invert vertical and horizontal mouse scrolling independently of the trackpad.
- **Scroll sideways while holding a key.** Turn vertical wheel movement into horizontal scrolling while holding a chosen key.
- **Side buttons.** Use mouse Back and Forward buttons in Finder, browsers and compatible apps.
- **Mouse button shortcuts.** Assign keys to extra buttons and side wheels, or use button-drag gestures for Spaces and Mission Control.
- **Middle click.** Turn a three-finger trackpad press into a middle click.
- **Apps to leave alone.** Exclude chosen apps from mouse enhancements.
- **Extra click filter.** Ignore accidental rapid clicks from worn mouse buttons without delaying normal clicks.
- **Key debounce.** Filter repeated letters caused by a worn keyboard.
- **Super key.** Use Caps Lock or a right-side modifier as a shortcut combination, with a separate tap action and app exclusions.
- **Keyboard shortcuts.** Manage feature shortcuts in one place, including optional takeover of supported macOS shortcuts while a feature is active.

### Clipboard, files and links

- **Clipboard history.** Search local text, image and file history, pin favorites, preview entries and paste with shortcuts.
- **Auto clear clipboard.** Clear the system clipboard after a delay, sleep or lock, while keeping saved history.
- **Paste as plain text.** Paste without formatting while preserving the original clipboard content.
- **Shelf.** Park files, text and links near your cursor while dragging, then drop or share them later.
- **Finder shortcuts.** Move files with ⌘X and ⌘V, rename with F2, or paste copied images as PNG files.
- **Clean URL.** Remove tracking parameters from links, manually or automatically.
- **Disk image installer.** Install an app from a mounted disk image and eject it, with optional download cleanup. Place an empty `.vorssaint-no-install` file in a build folder to skip prompts for images in that folder and its subfolders. Removing the file restores prompts. Hidden mounts and images in system temporary folders are always skipped. Other visible mounts can prompt, including scripted mounts in unmarked folders. For an untagged image outside Downloads, moving it to Trash requires selecting that option for the current install.

### Everyday tools

- **Dynamic Island.** Keep music, notifications, calendars, timers, downloads and everyday controls around the camera cutout, or a simulated one on other Macs. Customize sections and shortcuts, with optional lyrics, a live equalizer, camera preview and file tools.
- **AI agents.** Follow Claude, Codex, OpenCode, GitHub Copilot and Cursor in the Dynamic Island: plan limits and when they reset where available, tokens, API value, models, projects and live work, with a notice when a long task finishes. Codex's banked resets can be used from there too, and each extra Codex account (`CODEX_HOME`) can have a limits card of its own. Copilot uses local CLI/app session logs; its token totals update when shutdown metrics arrive, and aggregate API-value estimates use base rates. Cursor follows local agent transcripts under `~/.cursor/projects/*/agent-transcripts/` for live work and finish notices. Replies that include token counts, a message ID and a timestamp also contribute to usage history. Cursor plan credits are not read from the network.
- **Command Bar.** Search apps, windows, files, clipboard history, snippets and app menu commands from one field. Calculate, convert units, find emoji or run saved scripts.
- **Quick panel.** Open a floating palette of favorite tools with ⌃⌘V.
- **Quick toggles.** Switch appearance, hide desktop icons, eject disks, empty the Trash, lock the screen and more.
- **Quit apps.** See every open app in one list and quit them one by one, all at once or all but the one in front.
- **Radial menu.** Open a customizable wheel of apps, files, shortcuts and tools around the pointer, with profiles and submenus.
- **Scratchpad.** Keep autosaved notes in tabs, with Markdown preview and export, in a floating window or Dynamic Island.
- **Cleaning Mode.** Lock keyboard input while cleaning, with a black screen or a small visible indicator.

### Capture and create

- **Screen capture.** Switch between screenshots, recording, text recognition and color picking in one selector with a pixel magnifier.
- **Screenshot.** Capture an area, window, screen or scrolling page. Annotate, crop, redact, add backgrounds and watermarks, pin captures, send them through the Share menu or share an expiring link.
- **Screen recording.** Record with separate system-audio and microphone tracks. Trim, cut, add automatic zooms, blur private details and export video or GIFs, or share an expiring link.
- **Camera preview.** Check your camera in a floating mirror or Dynamic Island before a call.
- **Copy text from screen.** Recognize text offline from any screen area, or read a QR code.
- **Color picker.** Copy a screen color as HEX, RGB, HSL or SwiftUI code.
- **Media tools.** Compress and edit videos, batch-convert images, add watermarks, make GIFs and extract text, all locally.

### App management

- **App updates.** Check store apps, package-managed apps and supported developer feeds in one list. Install managed updates together or open an app's own updater.
- **Cleaner.** Remove caches, logs and app leftovers, manually or on a schedule.
- **Messaging downloads.** Review, organize or move messaging downloads to the Trash using retention rules.
- **Uninstaller.** Remove apps and review their related caches, preferences and helpers before moving them to the Trash.
- **Homebrew manager.** Search, install and remove formulae and casks without opening a terminal.
- **Port manager.** Find processes listening on network ports and stop them with Kill Process when installed.

### Energy and display

- **Keep awake.** Keep your Mac working on a timer, with the lid closed, or while selected apps, power or external displays are present.
- **Displays.** Control individual displays and brightness, with hardware control where supported, half or quarter steps for the brightness keys, optional extra dimming below a monitor's minimum, software dimming as a fallback, and the volume and mute of a monitor's built-in speakers.
- **Extra brightness.** Use a MacBook Pro XDR display's HDR headroom to go beyond its normal maximum brightness.
- **Bluetooth on sleep.** Disconnect Bluetooth during sleep and restore it on wake only if Odadding turned it off.

## Privacy and network

Like Vorssaint, Odadding has no account, analytics or tracking. The network is touched only by things you start or can see: update checks (against this repository), the speed test, Homebrew actions and optional lyric lookup.

Two features still talk to servers run by the Vorssaint project, because the fork has no servers of its own:

- **Share links** for screenshots and recordings upload to Vorssaint's temporary sharing service.
- **Send feedback** goes to Vorssaint's feedback endpoint.

Avoid those two if you don't want anything to reach Vorssaint. More detail in the upstream [privacy notes](docs/PRIVACY.md).

## When something misbehaves

[Troubleshooting](docs/TROUBLESHOOTING.md) covers launch problems, permissions and missing previews. Thumbnails in the switcher need **Screen & System Audio Recording**; most mouse and keyboard features need **Accessibility**.

## License and credits

Odadding is free software under the [GPL 3.0 or later](LICENSE), the same license as Vorssaint. The original code is copyright 2026 Vorssaint, and the copyright notices in the source are kept as the license requires.

The Vorssaint name, logo and look belong to their owner ([TRADEMARKS.md](TRADEMARKS.md)), which is why this fork uses its own name and icons.

Thanks to [Vorssaint](https://github.com/vorssaint/vorssaint-utils) and its contributors for the app this is built on.
