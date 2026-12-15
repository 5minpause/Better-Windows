import Foundation
import Observation

@Observable
final class AppController {
    static let nudgeRange: ClosedRange<Double> = 1...200

    private static let shortcutKey = "toggleShortcut"
    private static let nudgeDistanceKey = "nudgeDistance"
    private static let defaultNudgeDistance: Double = 10

    @ObservationIgnored let mode = KeyboardMode()
    @ObservationIgnored private var hotKey: GlobalHotKey?

    private(set) var shortcut: KeyCombo
    private(set) var nudgeDistance: Double
    private(set) var hotKeyAvailable = false

    init() {
        let defaults = UserDefaults.standard
        shortcut = defaults.data(forKey: Self.shortcutKey)
            .flatMap { try? JSONDecoder().decode(KeyCombo.self, from: $0) }
            ?? .default
        let storedDistance = defaults.double(forKey: Self.nudgeDistanceKey)
        nudgeDistance = Self.nudgeRange.contains(storedDistance) ? storedDistance : Self.defaultNudgeDistance
        mode.toggleShortcut = shortcut
        mode.nudgeDistance = nudgeDistance
        registerHotKey()
        if !AccessibilityPermission.isTrusted {
            AccessibilityPermission.requestAccess()
        }
    }

    func setShortcut(_ combo: KeyCombo) {
        shortcut = combo
        mode.toggleShortcut = combo
        UserDefaults.standard.set(try? JSONEncoder().encode(combo), forKey: Self.shortcutKey)
        registerHotKey()
    }

    func setNudgeDistance(_ distance: Double) {
        nudgeDistance = min(max(distance.rounded(), Self.nudgeRange.lowerBound), Self.nudgeRange.upperBound)
        mode.nudgeDistance = nudgeDistance
        UserDefaults.standard.set(nudgeDistance, forKey: Self.nudgeDistanceKey)
    }

    func suspendHotKey() {
        hotKey?.unregister()
        hotKey = nil
    }

    func registerHotKey() {
        suspendHotKey()
        let mode = mode
        hotKey = GlobalHotKey(keyCode: shortcut.keyCode, modifiers: shortcut.modifiers.carbonFlags) { mode.toggle() }
        hotKeyAvailable = hotKey != nil
    }
}
