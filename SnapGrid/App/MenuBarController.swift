import AppKit

/// Owns the menu bar status item and builds its menu.
public final class MenuBarController: NSObject {
    private var statusItem: NSStatusItem?

    public var onOpenSettings: () -> Void = {}
    public var onCheckForUpdates: () -> Void = {}
    public var onQuit: () -> Void = {}
    public var onSnap: (SnapAction) -> Void = { _ in }

    public override init() {
        super.init()
    }

    public func install() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem = item

        configureButton(item.button)

        let menu = buildMenu()
        item.menu = menu
    }

    // MARK: - Private

    private func configureButton(_ button: NSStatusBarButton?) {
        guard let button else { return }
        let configuration = NSImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        button.image = NSImage(
            systemSymbolName: "rectangle.split.2x1.fill",
            accessibilityDescription: "SnapGrid"
        )?.withSymbolConfiguration(configuration)
        button.image?.isTemplate = true
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()
        menu.minimumWidth = 260

        let header = NSMenuItem(title: "SnapGrid", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        menu.addItem(.separator())

        let settings = NSMenuItem(title: "Settings…", action: #selector(handleSettings), keyEquivalent: ",")
        settings.target = self
        menu.addItem(settings)

        let updates = NSMenuItem(title: "Check for Updates…", action: #selector(handleUpdates), keyEquivalent: "")
        updates.target = self
        menu.addItem(updates)

        menu.addItem(.separator())

        let snap = NSMenuItem(title: "Snap Front Window", action: nil, keyEquivalent: "")
        snap.submenu = snapSubmenu()
        menu.addItem(snap)

        menu.addItem(.separator())

        let quit = NSMenuItem(title: "Quit SnapGrid", action: #selector(handleQuit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)

        return menu
    }

    private func snapSubmenu() -> NSMenu {
        let submenu = NSMenu()
        let actions: [(SnapAction, String, String)] = [
            (.leftHalf, "Left Half", "⌃⌥←"),
            (.rightHalf, "Right Half", "⌃⌥→"),
            (.maximize, "Maximize", "⌃⌥↑"),
            (.restore, "Restore / Center", "⌃⌥↓"),
            (.topLeft, "Top Left", "⌃⌥⌘←"),
            (.topRight, "Top Right", "⌃⌥⌘→"),
            (.bottomLeft, "Bottom Left", "⌃⌥⇧←"),
            (.bottomRight, "Bottom Right", "⌃⌥⇧→"),
        ]

        for (action, title, shortcut) in actions {
            let item = NSMenuItem(title: title, action: #selector(handleSnap(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = action.rawValue
            item.keyEquivalentModifierMask = []
            // Show the shortcut as a right-aligned badge instead of a real keyEquivalent.
            item.attributedTitle = attributed(title: title, badge: shortcut)
            submenu.addItem(item)
        }
        return submenu
    }

    private func attributed(title: String, badge: String) -> NSAttributedString {
        let string = NSMutableAttributedString(string: title + "\t" + badge)
        string.addAttribute(.font, value: NSFont.menuFont(ofSize: 0), range: NSRange(location: 0, length: string.length))
        return string
    }

    // MARK: - Actions

    @objc private func handleSettings() {
        onOpenSettings()
    }

    @objc private func handleUpdates() {
        onCheckForUpdates()
    }

    @objc private func handleSnap(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let action = SnapAction(rawValue: raw)
        else {
            return
        }
        onSnap(action)
    }

    @objc private func handleQuit() {
        onQuit()
    }
}
