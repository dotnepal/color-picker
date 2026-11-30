import AppKit

final class SettingsWindowController: NSWindowController {
    /// Applies the new shortcut; returns false if it could not be registered.
    var apply: ((Shortcut?) -> Bool)?

    var onAppearanceChange: ((AppearancePreference) -> Void)?

    private let appearancePopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let recorder = ShortcutRecorderView(frame: .zero)
    private let errorLabel = NSTextField(labelWithString: "")
    private var errorRow: NSGridRow!

    init(current: Shortcut?) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 170),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Settings"
        window.isReleasedWhenClosed = false
        super.init(window: window)

        recorder.shortcut = current
        recorder.onChange = { [weak self] in self?.change(to: $0) }

        let reset = NSButton(title: "Reset to Default", target: self, action: #selector(resetToDefault))
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 11)

        appearancePopup.addItems(withTitles: AppearancePreference.allCases.map(\.title))
        appearancePopup.target = self
        appearancePopup.action = #selector(appearanceChanged)

        let grid = NSGridView(views: [
            [NSTextField(labelWithString: "Pick Color shortcut:"), recorder, reset],
            [NSTextField(labelWithString: "Appearance:"), appearancePopup],
        ])
        grid.addRow(with: [errorLabel])
        grid.column(at: 0).xPlacement = .trailing
        grid.rowAlignment = .firstBaseline
        grid.columnSpacing = 8
        grid.rowSpacing = 12
        grid.cell(for: errorLabel)?.row?.mergeCells(in: NSRange(location: 0, length: 3))
        errorRow = grid.row(at: 2)
        errorRow.isHidden = true
        recorder.widthAnchor.constraint(greaterThanOrEqualToConstant: 130).isActive = true
        grid.translatesAutoresizingMaskIntoConstraints = false

        let content = window.contentView!
        content.addSubview(grid)
        NSLayoutConstraint.activate([
            grid.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            grid.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
        ])
        grid.layoutSubtreeIfNeeded()
        let fit = grid.fittingSize
        window.setContentSize(NSSize(width: fit.width + 48, height: fit.height + 48))
        window.center()
    }

    required init?(coder: NSCoder) { fatalError("not supported") }

    func show(current: Shortcut?, appearance: AppearancePreference) {
        recorder.shortcut = current
        appearancePopup.selectItem(at: AppearancePreference.allCases.firstIndex(of: appearance) ?? 0)
        showError(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    private func change(to new: Shortcut?) {
        if apply?(new) == true {
            recorder.shortcut = new
            showError(nil)
        } else {
            showError("That shortcut is already in use by another app.")
        }
    }

    private func showError(_ message: String?) {
        errorLabel.stringValue = message ?? ""
        errorRow.isHidden = message == nil
    }

    @objc private func appearanceChanged() {
        onAppearanceChange?(AppearancePreference.allCases[appearancePopup.indexOfSelectedItem])
    }

    @objc private func resetToDefault() {
        change(to: .default)
    }
}
