import AppKit
import ApplicationServices

enum AccessibilityPermission {
    static var isTrusted: Bool { AXIsProcessTrusted() }

    static func requestAccess() {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    static func openSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else { return }
        NSWorkspace.shared.open(url)
    }
}

struct AXWindow {
    private static let messagingTimeout: Float = 1
    private static let enhancedUserInterface = "AXEnhancedUserInterface" as CFString
    private static let fullScreen = "AXFullScreen" as CFString

    let element: AXUIElement
    let application: AXUIElement
    let runningApplication: NSRunningApplication

    static func focused() -> AXWindow? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        let appElement = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(appElement, messagingTimeout)
        let window: AXUIElement? = appElement.value(kAXFocusedWindowAttribute) ?? appElement.value(kAXMainWindowAttribute)
        guard let window else { return nil }
        AXUIElementSetMessagingTimeout(window, messagingTimeout)
        return AXWindow(element: window, application: appElement, runningApplication: app)
    }

    var isAlive: Bool { Self.isAlive(element) }

    static func isAlive(_ element: AXUIElement) -> Bool {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &value) != .invalidUIElement
    }

    var isFullScreen: Bool {
        (element.value(Self.fullScreen as String) as Bool?) ?? false
    }

    var isResizable: Bool {
        var settable: DarwinBoolean = false
        return AXUIElementIsAttributeSettable(element, kAXSizeAttribute as CFString, &settable) == .success && settable.boolValue
    }

    var frame: CGRect? {
        guard let positionValue: AXValue = element.value(kAXPositionAttribute),
              let sizeValue: AXValue = element.value(kAXSizeAttribute)
        else { return nil }
        var origin = CGPoint.zero
        var size = CGSize.zero
        guard AXValueGetValue(positionValue, .cgPoint, &origin),
              AXValueGetValue(sizeValue, .cgSize, &size)
        else { return nil }
        return CGRect(origin: origin, size: size)
    }

    func setFrame(_ frame: CGRect) {
        withEnhancedUserInterfaceDisabled {
            if isResizable {
                setSize(frame.size)
                setOrigin(frame.origin)
                setSize(frame.size)
            } else if let current = self.frame {
                setOrigin(CGPoint(x: frame.midX - current.width / 2, y: frame.midY - current.height / 2))
            }
        }
    }

    private func setOrigin(_ origin: CGPoint) {
        var origin = origin
        guard let value = AXValueCreate(.cgPoint, &origin) else { return }
        AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, value)
    }

    private func setSize(_ size: CGSize) {
        var size = size
        guard let value = AXValueCreate(.cgSize, &size) else { return }
        AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, value)
    }

    private func withEnhancedUserInterfaceDisabled(_ body: () -> Void) {
        let enabled = (application.value(Self.enhancedUserInterface as String) as Bool?) ?? false
        if enabled {
            AXUIElementSetAttributeValue(application, Self.enhancedUserInterface, kCFBooleanFalse)
        }
        body()
        if enabled {
            AXUIElementSetAttributeValue(application, Self.enhancedUserInterface, kCFBooleanTrue)
        }
    }
}

private extension AXUIElement {
    func value<T>(_ attribute: String) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, attribute as CFString, &value) == .success else { return nil }
        return value as? T
    }
}
