# Changelog

## 1.3.0 - 2026-11-30

### Added
- **Appearance** setting in Settings…: System, Light or Dark. Default is System; the choice is remembered. Applies to Settings, About and the menu; the menu bar icon is unchanged.
- App icon (Hue Drop) for the app bundle.

### Changed
- About and Settings windows are sized to their content; Settings uses an aligned layout.
- README gains screenshots and an Origin section crediting the upstream repository.

## 1.2.0 - 2026-11-30

### Added
- **About Color Picker** window with logo, version, build, GitHub and feedback buttons, and license (MIT).

## 1.1.0 - 2026-11-30

### Added
- Global shortcut for Pick Color (default ⌃⌥⌘P), works from any app.
- **Settings…** menu item with a window to record, clear or reset the shortcut.

### Changed
- The hardcoded ⌘P menu shortcut is replaced by the configurable shortcut.
- `Sources/main.swift` renamed to `Sources/App.swift` (needed for `@main` in a multi-file module).

## 1.0.0

- Initial release: menu bar color picker with a history of the last 10 colors.
