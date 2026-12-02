import AppKit
import ServiceManagement

private enum Keys {
    static let startWhenOpened = "startWhenOpened"
    static let amberIcon = "amberIcon"
    static let idleLimit = "idleLimit"
    static let interval = "interval"
    static let askedForAccessibility = "askedForAccessibility"
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let defaults = UserDefaults.standard
    private var keeper: Keeper!
    private var statusItem: NSStatusItem!
    private var menu: NSMenu!

    private let headerItem = NSMenuItem()
    private let toggleItem = NSMenuItem()
    private let offAfterItem = NSMenuItem()
    private let accessibilityItem = NSMenuItem()
    private let launchAtLoginItem = NSMenuItem()
    private let startWhenOpenedItem = NSMenuItem()
    private let amberIconItem = NSMenuItem()

    /// Choices for "Turn Off After", in seconds. Zero means no timer.
    private static let offAfterChoices: [(title: String, seconds: TimeInterval)] = [
        ("Never", 0),
        ("5 Minutes", 5 * 60),
        ("10 Minutes", 10 * 60),
        ("15 Minutes", 15 * 60),
        ("30 Minutes", 30 * 60),
        ("1 Hour", 60 * 60),
        ("2 Hours", 2 * 60 * 60),
        ("3 Hours", 3 * 60 * 60),
        ("5 Hours", 5 * 60 * 60),
    ]
    private var offAfterChoiceItems: [NSMenuItem] = []

    /// When the lights turn off on their own, if a timer is set.
    private var offAt: Date?
    private var offAfter: TimeInterval = 0
    private var offTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        defaults.register(defaults: [
            Keys.startWhenOpened: true,
            Keys.amberIcon: false,
            Keys.idleLimit: 180.0,
            Keys.interval: 60.0,
        ])
        keeper = Keeper(idleLimit: defaults.double(forKey: Keys.idleLimit),
                        interval: defaults.double(forKey: Keys.interval))

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        menu = buildMenu()
        if let button = statusItem.button {
            // Left click toggles; right click or Control-click opens the menu.
            button.target = self
            button.action = #selector(statusItemClicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Timers don't count time asleep (lid closed), so recheck the deadline on wake.
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(checkOffTimer),
            name: NSWorkspace.didWakeNotification, object: nil)

        if defaults.bool(forKey: Keys.startWhenOpened) { start() }
        refresh()
    }

    func applicationWillTerminate(_ notification: Notification) {
        keeper.stop()
    }

    // MARK: - Menu

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false

        headerItem.isEnabled = false
        menu.addItem(headerItem)
        menu.addItem(.separator())

        configure(toggleItem, action: #selector(toggle), key: "s")
        menu.addItem(toggleItem)

        let offAfterMenu = NSMenu()
        offAfterMenu.autoenablesItems = false
        for (index, choice) in Self.offAfterChoices.enumerated() {
            let item = NSMenuItem()
            configure(item, title: choice.title, action: #selector(chooseOffAfter(_:)))
            item.tag = index
            offAfterMenu.addItem(item)
            if index == 0 { offAfterMenu.addItem(.separator()) }
            offAfterChoiceItems.append(item)
        }
        offAfterItem.title = "Turn Off After"
        offAfterItem.submenu = offAfterMenu
        menu.addItem(offAfterItem)

        configure(accessibilityItem, title: "Allow Idle Nudge…", action: #selector(openAccessibility))
        accessibilityItem.toolTip = "LightsOn needs Accessibility permission to reset the idle timer."
        menu.addItem(accessibilityItem)

        menu.addItem(.separator())
        configure(launchAtLoginItem, title: "Launch at Login", action: #selector(toggleLaunchAtLogin))
        menu.addItem(launchAtLoginItem)
        configure(startWhenOpenedItem, title: "Lights On When Opened", action: #selector(toggleStartWhenOpened))
        menu.addItem(startWhenOpenedItem)
        configure(amberIconItem, title: "Amber Icon When On", action: #selector(toggleAmberIcon))
        menu.addItem(amberIconItem)

        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit LightsOn", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
        return menu
    }

    private func configure(_ item: NSMenuItem, title: String = "", action: Selector, key: String = "") {
        item.title = title
        item.action = action
        item.keyEquivalent = key
        item.target = self
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
    }

    private func refresh() {
        let active = keeper.isActive
        statusItem.button?.image = Glyph.menuBarImage(lit: active, amber: defaults.bool(forKey: Keys.amberIcon))
        statusItem.button?.setAccessibilityLabel(active ? "LightsOn, on" : "LightsOn, off")
        statusItem.button?.setAccessibilityHelp("Click to toggle. Right-click for options.")

        let until = offAt.map { " until " + $0.formatted(date: .omitted, time: .shortened) } ?? ""
        headerItem.title = active ? "Keeping your Mac awake\(until)" : "Paused — your Mac can sleep"
        statusItem.button?.toolTip = (active ? "LightsOn: keeping your Mac awake\(until)" : "LightsOn: paused")
            + "\nClick to turn lights \(active ? "off" : "on"), right-click for options"
        toggleItem.title = active ? "Lights Off" : "Lights On"
        for (item, choice) in zip(offAfterChoiceItems, Self.offAfterChoices) {
            item.state = active && choice.seconds == offAfter ? .on : .off
        }

        accessibilityItem.isHidden = Keeper.canNudge
        if !Keeper.canNudge {
            accessibilityItem.image = NSImage(systemSymbolName: "exclamationmark.triangle",
                                              accessibilityDescription: "Permission needed")
        }

        launchAtLoginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        startWhenOpenedItem.state = defaults.bool(forKey: Keys.startWhenOpened) ? .on : .off
        amberIconItem.state = defaults.bool(forKey: Keys.amberIcon) ? .on : .off
    }

    // MARK: - Actions

    private func start() {
        keeper.start()
        // Ask for Accessibility once; afterwards the menu item stays as a reminder.
        if !Keeper.canNudge && !defaults.bool(forKey: Keys.askedForAccessibility) {
            defaults.set(true, forKey: Keys.askedForAccessibility)
            Keeper.requestNudgePermission()
        }
    }

    @objc private func statusItemClicked() {
        guard let event = NSApp.currentEvent else { return toggle() }
        let wantsMenu = event.type == .rightMouseUp || event.modifierFlags.contains(.control)
        if wantsMenu { showMenu() } else { toggle() }
    }

    private func showMenu() {
        // Attach the menu only while it is shown, so a plain left click keeps toggling.
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func toggle() {
        // A manual toggle always clears the timer: off is off, and a click on means on for good.
        setOffTimer(0)
        if keeper.isActive { keeper.stop() } else { start() }
        refresh()
    }

    @objc private func chooseOffAfter(_ sender: NSMenuItem) {
        // Picking a time also turns the lights on.
        if !keeper.isActive { start() }
        setOffTimer(Self.offAfterChoices[sender.tag].seconds)
        refresh()
    }

    /// Turns the lights off after `seconds`, replacing any earlier timer. Zero clears it.
    private func setOffTimer(_ seconds: TimeInterval) {
        offTimer?.invalidate()
        offTimer = nil
        offAfter = seconds
        offAt = nil
        guard seconds > 0 else { return }
        offAt = Date().addingTimeInterval(seconds)
        armOffTimer()
    }

    private func armOffTimer() {
        guard let offAt else { return }
        offTimer?.invalidate()
        let timer = Timer(fire: offAt, interval: 0, repeats: false) { [weak self] _ in
            self?.checkOffTimer()
        }
        timer.tolerance = 5
        RunLoop.main.add(timer, forMode: .common)
        offTimer = timer
    }

    @objc private func checkOffTimer() {
        guard let offAt else { return }
        // Not due yet (woke early): re-arm so time spent asleep doesn't delay it.
        guard offAt <= Date() else { return armOffTimer() }
        setOffTimer(0)
        keeper.stop()
        refresh()
    }

    @objc private func openAccessibility() {
        Keeper.requestNudgePermission()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "Couldn't change Launch at Login"
            alert.runModal()
        }
        if service.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
        refresh()
    }

    @objc private func toggleStartWhenOpened() {
        defaults.set(!defaults.bool(forKey: Keys.startWhenOpened), forKey: Keys.startWhenOpened)
        refresh()
    }

    @objc private func toggleAmberIcon() {
        defaults.set(!defaults.bool(forKey: Keys.amberIcon), forKey: Keys.amberIcon)
        refresh()
    }
}
