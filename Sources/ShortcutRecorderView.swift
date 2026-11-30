import AppKit
import Carbon.HIToolbox

final class ShortcutRecorderView: NSButton {
    var onChange: ((Shortcut?) -> Void)?

    var shortcut: Shortcut? {
        didSet { refreshTitle() }
    }

    private var monitor: Any?

    private static let specialKeys: [Int: String] = [
        kVK_Space: "Space", kVK_Return: "↩", kVK_Tab: "⇥",
        kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
        kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
    ]

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        bezelStyle = .rounded
        target = self
        action = #selector(toggleRecording)
        refreshTitle()
    }

    required init?(coder: NSCoder) { fatalError("not supported") }

    deinit { stopRecording() }

    private func refreshTitle() {
        title = shortcut?.displayString ?? "Click to record"
    }

    @objc private func toggleRecording() {
        monitor == nil ? startRecording() : cancelRecording()
    }

    private func startRecording() {
        title = "Press shortcut…"
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handle(event)
            return nil
        }
    }

    private func cancelRecording() {
        stopRecording()
        refreshTitle()
    }

    private func stopRecording() {
        if let monitor = monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }

    private func handle(_ event: NSEvent) {
        let code = Int(event.keyCode)
        if code == kVK_Escape { return cancelRecording() }
        if code == kVK_Delete || code == kVK_ForwardDelete {
            stopRecording()
            onChange?(nil)
            refreshTitle()
            return
        }

        let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
        guard !flags.isDisjoint(with: [.command, .option, .control]) else {
            NSSound.beep()
            return
        }

        let label = Self.specialKeys[code]
            ?? event.charactersIgnoringModifiers?.uppercased()
            ?? ""
        guard !label.isEmpty else {
            NSSound.beep()
            return
        }

        stopRecording()
        onChange?(Shortcut(
            keyCode: UInt32(code),
            modifiers: Shortcut.carbonModifiers(from: flags),
            label: label
        ))
        refreshTitle()
    }
}
