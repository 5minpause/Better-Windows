import SwiftUI

@main
struct BetterWindowsApp: App {
    @State private var controller = AppController()

    var body: some Scene {
        MenuBarExtra("Better Windows", systemImage: "rectangle.split.2x1") {
            MenuContent()
                .environment(controller)
        }
        Window("Better Windows", id: SettingsView.windowID) {
            SettingsView()
                .environment(controller)
        }
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(AccessibilityPermission.isTrusted ? .suppressed : .presented)
    }
}

private struct MenuContent: View {
    @Environment(AppController.self) private var controller
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Arrange Window") {
            controller.mode.toggle()
        }
        .keyboardShortcut(controller.shortcut.menuShortcut)
        Divider()
        Button("Settings…") {
            openWindow(id: SettingsView.windowID)
            NSApp.activate()
        }
        .keyboardShortcut(",")
        Divider()
        Button("Quit") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}

private extension KeyCombo {
    var menuShortcut: KeyboardShortcut? {
        guard key.count == 1, let character = key.lowercased().first, character.isLetter || character.isNumber else { return nil }
        var eventModifiers: EventModifiers = []
        if modifiers.contains(.control) { eventModifiers.insert(.control) }
        if modifiers.contains(.option) { eventModifiers.insert(.option) }
        if modifiers.contains(.shift) { eventModifiers.insert(.shift) }
        if modifiers.contains(.command) { eventModifiers.insert(.command) }
        return KeyboardShortcut(KeyEquivalent(character), modifiers: eventModifiers)
    }
}
