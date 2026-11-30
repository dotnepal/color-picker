# ColorPicker

A minimal macOS menu bar color picker. Pick colors from any screen, keep a history of the last 10 colors, copy HEX values with one click.

![macOS](https://img.shields.io/badge/macOS-13.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## Screenshots

<p align="center">
  <img src="assets/screenshots/dialog-about.png" alt="About window" width="432"><br/>
  <img src="assets/screenshots/menubar.png" alt="Menu bar dropdown" width="226">
  <img src="assets/screenshots/dialog-shortcuts.png" alt="Settings window with shortcut recorder" width="536">
</p>

## Features

- Lives in your menu bar
- Pick colors from any screen using the native macOS color sampler
- Automatically copies HEX value to clipboard
- Keeps history of last 10 picked colors
- Click any color in history to copy it again
- Global shortcut (default ⌃⌥⌘P) to pick a color from any app, configurable in **Settings…**
- About window with version, GitHub and feedback links
- Appearance setting (System, Light or Dark) in **Settings…**
- Lightweight, no dependencies

## Installation

### From Source

Requires Xcode Command Line Tools and macOS 13+:

```bash
git clone https://github.com/YOUR_USERNAME/ColorPicker.git
cd ColorPicker
swift build -c release
mkdir -p ColorPicker.app/Contents/MacOS
cp .build/release/ColorPicker ColorPicker.app/Contents/MacOS/
cp Info.plist ColorPicker.app/Contents/
cp -r ColorPicker.app /Applications/
```

### Run

```bash
open /Applications/ColorPicker.app
```

## Usage

1. Click the eyedropper icon in your menu bar
2. Select **Pick Color** to sample any color on screen
3. The HEX value is automatically copied to your clipboard
4. Previous colors appear in the menu - click to copy again

### Change the shortcut

1. Choose **Settings…** (⌘,) from the menu
2. Click the shortcut button and press the new combination (must include ⌘, ⌃ or ⌥)
3. Press Delete to disable the shortcut, Esc to cancel, or **Reset to Default** for ⌃⌥⌘P

## Requirements

- macOS 13.0 (Ventura) or later

## Contributing

Pull requests are welcome. For major changes, please open an issue first.

## License

[MIT](LICENSE)
