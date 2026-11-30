import AppKit

final class SettingsWindowController: NSWindowController {
    /// Applies the new shortcut; returns false if it could not be registered.
    var apply: ((Shortcut?) -> Bool)?

    private let recorder = ShortcutRecorderView(frame: .zero)
    private let errorLabel = NSTextField(labelWithString: "")

    init(current: Shortcut?) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 140),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Settings"
        window.isReleasedWhenClosed = false
        super.init(window: window)

        recorder.shortcut = current
        recorder.onChange = { [weak self] in self?.change(to: $0) }

        let label = NSTextField(labelWithString: "Pick Color shortcut:")
        let reset = NSButton(title: "Reset to Default", target: self, action: #selector(resetToDefault))
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 11)

        let row = NSStackView(views: [label, recorder, reset])
        row.spacing = 8
        let stack = NSStackView(views: [row, errorLabel])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        let content = window.contentView!
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            recorder.widthAnchor.constraint(greaterThanOrEqualToConstant: 130),
            stack.centerYAnchor.constraint(equalTo: content.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: content.trailingAnchor, constant: -20),
        ])
        window.center()
    }

    required init?(coder: NSCoder) { fatalError("not supported") }

    func show(current: Shortcut?) {
        recorder.shortcut = current
        errorLabel.stringValue = ""
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    private func change(to new: Shortcut?) {
        if apply?(new) == true {
            recorder.shortcut = new
            errorLabel.stringValue = ""
        } else {
            errorLabel.stringValue = "That shortcut is already in use by another app."
        }
    }

    @objc private func resetToDefault() {
        change(to: .default)
    }
}
