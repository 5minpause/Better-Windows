import ServiceManagement
import SwiftUI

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
                    ShortcutRecorder()
                }
                LabeledContent("Nudge step") {
                    NudgeStepField()
                }
                ShortcutGrid()
                    .padding(.vertical, 4)
            }
            Section {
                Toggle("Launch at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin))
            }
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 580)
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

private struct NudgeStepField: View {
    @Environment(AppController.self) private var controller

    var body: some View {
        let distance = Binding(get: { controller.nudgeDistance }, set: controller.setNudgeDistance)
        HStack(spacing: 6) {
            TextField("Nudge step", value: distance, format: .number.precision(.fractionLength(0)))
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 52)
            Text("pt")
                .foregroundStyle(.secondary)
            Stepper("Nudge step", value: distance, in: AppController.nudgeRange)
                .labelsHidden()
        }
    }
}
