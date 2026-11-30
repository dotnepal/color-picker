import AppKit

final class AboutWindowController: NSWindowController {
    private static let repoURL = URL(string: "https://github.com/dotnepal/color-picker")!
    private static let feedbackURL = URL(string: "mailto:er.rustykodes@gmail.com")!

    init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 260, height: 260),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        super.init(window: window)

        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"

        let logo = NSImageView(image: Self.loadLogo())
        logo.imageScaling = .scaleProportionallyUpOrDown
        logo.widthAnchor.constraint(equalToConstant: 96).isActive = true
        logo.heightAnchor.constraint(equalToConstant: 96).isActive = true

        let name = NSTextField(labelWithString: "Color Picker")
        name.font = .systemFont(ofSize: 20, weight: .bold)

        let tagline = NSTextField(labelWithString: "Minimal menu bar color picker.")
        tagline.font = .systemFont(ofSize: 12)
        tagline.textColor = .secondaryLabelColor

        let versions = NSTextField(labelWithString: "Version \(version)\nBuild \(build)")
        versions.alignment = .center
        versions.font = .monospacedSystemFont(ofSize: 12, weight: .regular)

        let github = NSButton(title: "GitHub", target: self, action: #selector(openRepo))
        let feedback = NSButton(title: "Feedback", target: self, action: #selector(sendFeedback))
        let buttons = NSStackView(views: [github, feedback])
        buttons.spacing = 8

        let license = NSTextField(labelWithString: "License: MIT")
        license.font = .systemFont(ofSize: 11)
        license.textColor = .tertiaryLabelColor

        let stack = NSStackView(views: [logo, name, tagline, versions, buttons, license])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 12
        stack.setCustomSpacing(20, after: tagline)
        stack.setCustomSpacing(20, after: versions)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let content = window.contentView!
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: content.centerYAnchor),
        ])
        stack.layoutSubtreeIfNeeded()
        let fit = stack.fittingSize
        window.setContentSize(NSSize(width: fit.width + 80, height: fit.height + 48))
        window.center()
    }

    required init?(coder: NSCoder) { fatalError("not supported") }

    func show() {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    private static func loadLogo() -> NSImage {
        if let url = Bundle.main.url(forResource: "logo-hue-drop", withExtension: "svg"),
           let image = NSImage(contentsOf: url) {
            return image
        }
        return NSImage(systemSymbolName: "eyedropper", accessibilityDescription: "Color Picker") ?? NSImage()
    }

    @objc private func openRepo() {
        NSWorkspace.shared.open(Self.repoURL)
    }

    @objc private func sendFeedback() {
        NSWorkspace.shared.open(Self.feedbackURL)
    }
}
