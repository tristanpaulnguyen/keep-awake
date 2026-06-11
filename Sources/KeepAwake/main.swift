import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var caffeinateProcess: Process?
    private var statusMenuItem: NSMenuItem?
    private var durationMenuItems: [NSMenuItem] = []
    private var countdownTimer: Timer?
    private var endDate: Date?

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: [
            "NSStatusItem Preferred Position KeepAwake": 300
        ])

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.autosaveName = "KeepAwake"
        if let button = item.button {
            let image = NSImage(
                systemSymbolName: "cup.and.heat.waves.fill",
                accessibilityDescription: "Keep Awake"
            )
            image?.isTemplate = true
            button.image = image
            button.toolTip = "Keep Awake is on"
        }

        let menu = NSMenu()
        let status = NSMenuItem(title: "On indefinitely", action: nil, keyEquivalent: "")
        status.isEnabled = false
        statusMenuItem = status
        menu.addItem(status)
        menu.addItem(.separator())

        let durationMenu = NSMenu()
        addDuration(title: "Indefinitely", seconds: 0, to: durationMenu)
        durationMenu.addItem(.separator())
        addDuration(title: "15 minutes", seconds: 15 * 60, to: durationMenu)
        addDuration(title: "30 minutes", seconds: 30 * 60, to: durationMenu)
        addDuration(title: "1 hour", seconds: 60 * 60, to: durationMenu)
        addDuration(title: "2 hours", seconds: 2 * 60 * 60, to: durationMenu)
        addDuration(title: "4 hours", seconds: 4 * 60 * 60, to: durationMenu)
        addDuration(title: "8 hours", seconds: 8 * 60 * 60, to: durationMenu)
        durationMenu.addItem(.separator())

        let custom = NSMenuItem(
            title: "Custom...",
            action: #selector(selectCustomDuration),
            keyEquivalent: ""
        )
        custom.target = self
        durationMenu.addItem(custom)

        let duration = NSMenuItem(title: "Keep Awake For", action: nil, keyEquivalent: "")
        duration.submenu = durationMenu
        menu.addItem(duration)
        menu.addItem(.separator())

        let quit = NSMenuItem(
            title: "Quit and Allow Sleep",
            action: #selector(quitAndAllowSleep),
            keyEquivalent: "q"
        )
        quit.target = self
        menu.addItem(quit)

        item.menu = menu
        statusItem = item
        startCaffeinate()
        setDuration(seconds: 0)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.showMenu()
        }
    }

    private func addDuration(title: String, seconds: Int, to menu: NSMenu) {
        let item = NSMenuItem(
            title: title,
            action: #selector(selectDuration),
            keyEquivalent: ""
        )
        item.target = self
        item.representedObject = seconds
        durationMenuItems.append(item)
        menu.addItem(item)
    }

    private func showMenu() {
        statusItem?.button?.performClick(nil)
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        showMenu()
        return true
    }

    private func startCaffeinate() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = ["-dimsu"]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
            caffeinateProcess = process
        } catch {
            let alert = NSAlert()
            alert.messageText = "Keep Awake could not start"
            alert.informativeText = error.localizedDescription
            alert.runModal()
            NSApp.terminate(nil)
        }
    }

    @objc private func selectDuration(_ sender: NSMenuItem) {
        guard let seconds = sender.representedObject as? Int else { return }
        setDuration(seconds: seconds)
    }

    @objc private func selectCustomDuration() {
        NSApp.activate(ignoringOtherApps: true)

        let input = NSTextField(string: "60")
        input.alignment = .right
        input.frame = NSRect(x: 0, y: 0, width: 90, height: 24)

        let units = NSPopUpButton(frame: NSRect(x: 100, y: 0, width: 100, height: 26))
        units.addItems(withTitles: ["minutes", "hours"])

        let container = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 26))
        container.addSubview(input)
        container.addSubview(units)

        let alert = NSAlert()
        alert.messageText = "Keep Awake For"
        alert.informativeText = "Choose how long the Mac should stay awake."
        alert.accessoryView = container
        alert.addButton(withTitle: "Start Timer")
        alert.addButton(withTitle: "Cancel")

        guard alert.runModal() == .alertFirstButtonReturn,
              let amount = Double(input.stringValue),
              amount > 0 else {
            return
        }

        let multiplier = units.indexOfSelectedItem == 0 ? 60.0 : 3600.0
        setDuration(seconds: Int(amount * multiplier))
    }

    private func setDuration(seconds: Int) {
        countdownTimer?.invalidate()
        countdownTimer = nil
        endDate = seconds > 0 ? Date().addingTimeInterval(TimeInterval(seconds)) : nil

        for item in durationMenuItems {
            item.state = (item.representedObject as? Int) == seconds ? .on : .off
        }

        updateCountdown()

        guard endDate != nil else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateCountdown()
        }
        RunLoop.main.add(timer, forMode: .common)
        countdownTimer = timer
    }

    private func updateCountdown() {
        guard let endDate else {
            statusMenuItem?.title = "On indefinitely"
            statusItem?.button?.toolTip = "Keep Awake is on indefinitely"
            return
        }

        let remaining = Int(ceil(endDate.timeIntervalSinceNow))
        guard remaining > 0 else {
            countdownTimer?.invalidate()
            quitAndAllowSleep()
            return
        }

        let hours = remaining / 3600
        let minutes = (remaining % 3600) / 60
        let seconds = remaining % 60
        let countdown = hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)

        statusMenuItem?.title = "Time remaining: \(countdown)"
        statusItem?.button?.toolTip = "Keep Awake: \(countdown) remaining"
    }

    @objc private func quitAndAllowSleep() {
        countdownTimer?.invalidate()
        caffeinateProcess?.terminate()
        NSApp.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        caffeinateProcess?.terminate()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
