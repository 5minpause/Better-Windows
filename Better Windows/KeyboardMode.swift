import AppKit

final class KeyboardMode {
    private static let timeout: Duration = .seconds(5)

    private let hud = HUDPanel()
    private var target: AXWindow?
    private var tap: EventTap?
    private var consumedKeys: Set<Int64> = []
    private var halves = HalfSequence()
    private var history = FrameHistory<AXUIElement>()
    private var timeoutTask: Task<Void, Never>?

    var toggleShortcut = KeyCombo.default
    var nudgeDistance: CGFloat = 10

    var isActive: Bool { tap != nil }

    func toggle() {
        isActive ? exit() : enter()
    }

    private func enter() {
        guard AccessibilityPermission.isTrusted else {
            AccessibilityPermission.requestAccess()
            return
        }
        guard let window = AXWindow.focused(),
              let tap = EventTap(events: [.keyDown, .keyUp, .leftMouseDown, .rightMouseDown], handler: { [weak self] type, event in
                  self?.handle(type, event) ?? .pass
              })
        else {
            NSSound.beep()
            return
        }
        self.tap = tap
        target = window
        consumedKeys = []
        halves.reset()
        history.prune(keeping: AXWindow.isAlive)
        showHUD(near: window.frame)
        restartTimeout()
    }

    func exit() {
        tap?.stop()
        tap = nil
        target = nil
        timeoutTask?.cancel()
        timeoutTask = nil
        hud.hide()
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) -> EventTap.Decision {
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        switch type {
        case .keyDown:
            if toggleShortcut.matches(keyCode: Int(keyCode), flags: event.flags) {
                return .pass
            }
            guard let command = KeyBindings.command(keyCode: Int(keyCode), flags: event.flags) else {
                Task { self.exit() }
                return .pass
            }
            consumedKeys.insert(keyCode)
            if command.repeats || event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
                Task { self.perform(command) }
            }
            return .consume
        case .keyUp:
            return consumedKeys.remove(keyCode) == nil ? .pass : .consume
        default:
            Task { self.exit() }
            return .pass
        }
    }

    private func perform(_ command: ModeCommand) {
        guard let window = target, window.isAlive else {
            exit()
            return
        }
        restartTimeout()
        switch command {
        case .dismiss:
            exit()
        case .restore:
            restore(window)
        case .toggleMaximize:
            toggleMaximize(window)
        case .nudge(let direction):
            halves.reset()
            arrange(window) { frame, _, _ in
                Layout.nudged(frame, toward: direction, by: nudgeDistance)
            }
        case .center:
            arrange(window) { frame, display, _ in
                Layout.centered(frame, in: display.visibleFrame)
            }
        case .place(let direction):
            let placement = halves.resolve(direction, at: ProcessInfo.processInfo.systemUptime)
            arrange(window) { _, display, _ in
                Layout.frame(for: placement, in: display.visibleFrame)
            }
        case .moveToDisplay(let direction):
            arrange(window) { frame, display, displays in
                Layout.neighbor(of: display.visibleFrame, toward: direction, among: displays.map(\.visibleFrame))
                    .map { Layout.transfer(frame, from: display.visibleFrame, to: $0) }
            }
        }
    }

    private func toggleMaximize(_ window: AXWindow) {
        guard let frame = window.frame,
              let display = Display.containing(frame, among: Display.all())
        else {
            NSSound.beep()
            return
        }
        let maximized = history[window.element]?.maximized
        if Layout.approximatelyEqual(frame, display.visibleFrame) || maximized.map({ Layout.approximatelyEqual(frame, $0) }) == true {
            restore(window)
            return
        }
        let result = arrange(window) { _, display, _ in display.visibleFrame }
        history.markMaximized(result, for: window.element)
    }

    private func restore(_ window: AXWindow) {
        guard let original = history.take(window.element) else {
            NSSound.beep()
            return
        }
        halves.reset()
        window.setFrame(original)
        showHUD(near: window.frame)
    }

    @discardableResult
    private func arrange(_ window: AXWindow, to compute: (CGRect, Display, [Display]) -> CGRect?) -> CGRect? {
        let displays = Display.all()
        guard !window.isFullScreen,
              let frame = window.frame,
              let display = Display.containing(frame, among: displays),
              let target = compute(frame, display, displays)
        else {
            NSSound.beep()
            return nil
        }
        history.remember(frame, for: window.element)
        history.markMaximized(nil, for: window.element)
        window.setFrame(target)
        let result = window.frame
        showHUD(near: result)
        return result
    }

    private func showHUD(near frame: CGRect?) {
        guard let target else { return }
        let displays = Display.all()
        let screen = frame.flatMap { Display.containing($0, among: displays) }?.screen ?? NSScreen.main
        guard let screen else { return }
        hud.show(for: target.runningApplication, on: screen)
    }

    private func restartTimeout() {
        timeoutTask?.cancel()
        timeoutTask = Task { [weak self] in
            try? await Task.sleep(for: Self.timeout)
            guard !Task.isCancelled else { return }
            self?.exit()
        }
    }
}
