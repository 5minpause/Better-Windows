import AppKit
import Carbon.HIToolbox
import SwiftUI

struct ShortcutRecorder: View {
    @Environment(AppController.self) private var controller
    @State private var monitor: Any?
    @State private var rejected = false

    private var isRecording: Bool { monitor != nil }

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 6) {
                if !controller.hotKeyAvailable && !isRecording {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.yellow)
                        .help("This shortcut is already used by another app")
                }
                Button(action: toggleRecording) {
                    Group {
                        if isRecording {
                            Text("Press shortcut…")
                        } else {
                            Text(verbatim: controller.shortcut.label)
                                .monospaced()
                        }
                    }
                    .frame(minWidth: 110)
                }
                .help("Click and press a new shortcut. Esc cancels.")
                Button {
                    controller.setShortcut(.default)
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(.borderless)
                .help("Reset to default")
                .opacity(controller.shortcut == .default ? 0 : 1)
                .disabled(controller.shortcut == .default)
            }
            if rejected {
                Text("Include ⌘ or ⌃")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear(perform: stopRecording)
    }

    private func toggleRecording() {
        isRecording ? stopRecording() : startRecording()
    }

    private func startRecording() {
        controller.suspendHotKey()
        rejected = false
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            record(event)
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        let keyCode = Int(event.keyCode)
        let modifiers = KeyCombo.Modifiers(event.cgEvent?.flags ?? [])
        if keyCode == kVK_Escape && modifiers.isEmpty {
            stopRecording()
            return
        }
        let combo = KeyCombo(
            keyCode: keyCode,
            modifiers: modifiers,
            key: KeyCombo.keyName(for: keyCode, characters: event.charactersIgnoringModifiers)
        )
        guard combo.isValid, !combo.key.isEmpty else {
            rejected = true
            NSSound.beep()
            return
        }
        controller.setShortcut(combo)
        stopRecording()
    }

    private func stopRecording() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
        controller.registerHotKey()
    }
}
