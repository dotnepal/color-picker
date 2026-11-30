import AppKit

class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var statusItem: NSStatusItem!
    var colorHistory: [String] = []
    let maxHistory = 10
    let hotKeys = HotKeyManager()
    var shortcut: Shortcut? = Shortcut.load()
    var appearance = AppearancePreference.load()
    var settings: SettingsWindowController?
    var about: AboutWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.appearance = appearance.nsAppearance

        hotKeys.onTrigger = { [weak self] in self?.pickColor() }
        if !hotKeys.register(shortcut) {
            NSLog("ColorPicker: could not register shortcut %@", shortcut?.displayString ?? "")
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = NSImage(systemSymbolName: "eyedropper", accessibilityDescription: "Color Picker")

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.appearance = appearance.nsAppearance

        let pickItem = NSMenuItem(title: "Pick Color", action: #selector(pickColor), keyEquivalent: "")
        if let shortcut = shortcut {
            if shortcut.label.count == 1, shortcut.label.unicodeScalars.allSatisfy({ $0.isASCII }) {
                pickItem.keyEquivalent = shortcut.label.lowercased()
                pickItem.keyEquivalentModifierMask = shortcut.modifierFlags
            } else {
                pickItem.title = "Pick Color  (\(shortcut.displayString))"
            }
        }
        menu.addItem(pickItem)
        menu.addItem(NSMenuItem.separator())

        if colorHistory.isEmpty {
            let item = NSMenuItem(title: "No colors yet", action: nil, keyEquivalent: "")
            item.isEnabled = false
            menu.addItem(item)
        } else {
            for hex in colorHistory {
                let item = NSMenuItem(title: hex, action: #selector(copyColor(_:)), keyEquivalent: "")
                item.image = makeColorImage(hex: hex)
                item.representedObject = hex
                menu.addItem(item)
            }
            menu.addItem(NSMenuItem.separator())
            menu.addItem(NSMenuItem(title: "Clear History", action: #selector(clearHistory), keyEquivalent: ""))
        }

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "About Color Picker", action: #selector(showAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc func pickColor() {
        NSColorSampler().show { [weak self] color in
            guard let self = self, let color = color else { return }
            let hex = self.colorToHex(color)

            self.colorHistory.removeAll { $0 == hex }
            self.colorHistory.insert(hex, at: 0)
            if self.colorHistory.count > self.maxHistory {
                self.colorHistory = Array(self.colorHistory.prefix(self.maxHistory))
            }

            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(hex, forType: .string)
        }
    }

    @objc func openSettings() {
        if settings == nil {
            let controller = SettingsWindowController(current: shortcut)
            controller.apply = { [weak self] in self?.applyShortcut($0) ?? false }
            controller.onAppearanceChange = { [weak self] in self?.applyAppearance($0) }
            settings = controller
        }
        settings?.show(current: shortcut, appearance: appearance)
    }

    @objc func showAbout() {
        if about == nil { about = AboutWindowController() }
        about?.show()
    }

    func applyAppearance(_ new: AppearancePreference) {
        appearance = new
        new.save()
        NSApp.appearance = new.nsAppearance
    }

    func applyShortcut(_ new: Shortcut?) -> Bool {
        guard hotKeys.register(new) else { return false }
        shortcut = new
        Shortcut.save(new)
        return true
    }

    @objc func copyColor(_ sender: NSMenuItem) {
        if let hex = sender.representedObject as? String {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(hex, forType: .string)
        }
    }

    @objc func clearHistory() {
        colorHistory.removeAll()
    }

    func colorToHex(_ color: NSColor) -> String {
        guard let rgb = color.usingColorSpace(.sRGB) else { return "#FFFFFF" }
        let r = Int(rgb.redComponent * 255)
        let g = Int(rgb.greenComponent * 255)
        let b = Int(rgb.blueComponent * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    func makeColorImage(hex: String) -> NSImage {
        let size = NSSize(width: 16, height: 16)
        let color = hexToColor(hex)
        return NSImage(size: size, flipped: false) { rect in
            color.setFill()
            NSBezierPath(roundedRect: rect.insetBy(dx: 1, dy: 1), xRadius: 3, yRadius: 3).fill()
            return true
        }
    }

    func hexToColor(_ hex: String) -> NSColor {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if h.hasPrefix("#") { h.removeFirst() }
        guard h.count == 6, let int = UInt64(h, radix: 16) else { return .white }
        return NSColor(
            red: CGFloat((int >> 16) & 0xFF) / 255,
            green: CGFloat((int >> 8) & 0xFF) / 255,
            blue: CGFloat(int & 0xFF) / 255,
            alpha: 1
        )
    }
}

@main
struct ColorPickerMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}
