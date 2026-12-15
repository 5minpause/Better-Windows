import AppKit
import SwiftUI

final class HUDPanel {
    private static let bottomInset: CGFloat = 80

    private lazy var panel: NSPanel = {
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        panel.level = .statusBar
        panel.isFloatingPanel = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        return panel
    }()

    func show(for application: NSRunningApplication, on screen: NSScreen) {
        let content = NSHostingView(rootView: HUDView(appName: application.localizedName ?? "", icon: application.icon))
        panel.contentView = content
        let size = content.fittingSize
        let visible = screen.visibleFrame
        let origin = CGPoint(x: visible.midX - size.width / 2, y: visible.minY + Self.bottomInset)
        panel.setFrame(CGRect(origin: origin, size: size), display: true)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
    }
}

private struct HUDView: View {
    let appName: String
    let icon: NSImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if let icon {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 24, height: 24)
                }
                Text(appName)
                    .font(.headline)
            }
            ShortcutGrid()
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .fixedSize()
    }
}

struct ShortcutGrid: View {
    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
            ForEach(Shortcut.modeKeys) { shortcut in
                GridRow {
                    Text(shortcut.keys)
                        .monospaced()
                        .foregroundStyle(.secondary)
                    Text(shortcut.action)
                }
            }
        }
    }
}

struct Shortcut: Identifiable {
    let keys: String
    let action: LocalizedStringKey

    var id: String { keys }

    static let modeKeys: [Shortcut] = [
        Shortcut(keys: "← → ↑ ↓", action: "Nudge"),
        Shortcut(keys: "⌘ ← → ↑ ↓", action: "Half screen"),
        Shortcut(keys: "⌘ ← ↑", action: "Quarter (press quickly)"),
        Shortcut(keys: "⌥ ← → ↑ ↓", action: "Move to next display"),
        Shortcut(keys: "↩", action: "Maximize / restore"),
        Shortcut(keys: "␣", action: "Center"),
        Shortcut(keys: "⌫", action: "Restore original size"),
        Shortcut(keys: "esc", action: "Done"),
    ]
}
