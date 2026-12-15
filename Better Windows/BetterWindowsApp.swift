import Carbon.HIToolbox
import ServiceManagement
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

@Observable
final class AppController {
    @ObservationIgnored let mode = KeyboardMode()
    @ObservationIgnored private var hotKey: GlobalHotKey?
    private(set) var hotKeyAvailable: Bool

    init() {
        let mode = mode
        hotKey = GlobalHotKey(keyCode: kVK_ANSI_M, modifiers: cmdKey | optionKey) { mode.toggle() }
        hotKeyAvailable = hotKey != nil
        if !AccessibilityPermission.isTrusted {
            AccessibilityPermission.requestAccess()
        }
    }
}

private struct MenuContent: View {
    @Environment(AppController.self) private var controller
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Arrange Window") {
            controller.mode.toggle()
        }
        .keyboardShortcut("m", modifiers: [.command, .option])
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

struct SettingsView: View {
    static let windowID = "settings"

    @Environment(AppController.self) private var controller
    @State private var trusted = AccessibilityPermission.isTrusted
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Section("Permission") {
                if trusted {
                    Label("Accessibility access granted", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Better Windows needs Accessibility access to move and resize other apps' windows.")
                        Button("Open System Settings…", action: AccessibilityPermission.openSettings)
                    }
                }
            }
            Section("Shortcuts") {
                LabeledContent("Arrange front window") {
                    HStack(spacing: 6) {
                        if !controller.hotKeyAvailable {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.yellow)
                                .help("This shortcut is already used by another app")
                        }
                        Text(verbatim: "⌥⌘M")
                            .monospaced()
                    }
                }
                ShortcutGrid()
                    .padding(.vertical, 4)
            }
            Section {
                Toggle("Launch at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin))
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 520)
        .task {
            while !Task.isCancelled {
                trusted = AccessibilityPermission.isTrusted
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("Launch at login failed: \(error)")
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
