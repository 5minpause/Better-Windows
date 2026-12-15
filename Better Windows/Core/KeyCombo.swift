import Carbon.HIToolbox
import CoreGraphics

struct KeyCombo: Codable, Equatable, Sendable {
    struct Modifiers: OptionSet, Codable, Hashable, Sendable {
        let rawValue: Int

        static let control = Modifiers(rawValue: 1 << 0)
        static let option = Modifiers(rawValue: 1 << 1)
        static let shift = Modifiers(rawValue: 1 << 2)
        static let command = Modifiers(rawValue: 1 << 3)

        init(rawValue: Int) {
            self.rawValue = rawValue
        }

        init(_ flags: CGEventFlags) {
            var modifiers: Modifiers = []
            if flags.contains(.maskControl) { modifiers.insert(.control) }
            if flags.contains(.maskAlternate) { modifiers.insert(.option) }
            if flags.contains(.maskShift) { modifiers.insert(.shift) }
            if flags.contains(.maskCommand) { modifiers.insert(.command) }
            self = modifiers
        }

        var carbonFlags: Int {
            var flags = 0
            if contains(.control) { flags |= controlKey }
            if contains(.option) { flags |= optionKey }
            if contains(.shift) { flags |= shiftKey }
            if contains(.command) { flags |= cmdKey }
            return flags
        }

        var symbols: String {
            [(Modifiers.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
                .filter { contains($0.0) }
                .map(\.1)
                .joined()
        }
    }

    static let `default` = KeyCombo(keyCode: kVK_ANSI_M, modifiers: [.control, .option], key: "M")

    let keyCode: Int
    let modifiers: Modifiers
    let key: String

    var label: String { modifiers.symbols + key }

    var isValid: Bool {
        !modifiers.isDisjoint(with: [.command, .control])
    }

    func matches(keyCode: Int, flags: CGEventFlags) -> Bool {
        keyCode == self.keyCode && Modifiers(flags) == modifiers
    }

    static func keyName(for keyCode: Int, characters: String?) -> String {
        if let special = specialKeyNames[keyCode] {
            return special
        }
        return (characters ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    private static let specialKeyNames: [Int: String] = [
        kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Return: "↩", kVK_ANSI_KeypadEnter: "⌤", kVK_Tab: "⇥", kVK_Space: "Space",
        kVK_Delete: "⌫", kVK_ForwardDelete: "⌦", kVK_Escape: "⎋",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5",
        kVK_F6: "F6", kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10",
        kVK_F11: "F11", kVK_F12: "F12", kVK_F13: "F13", kVK_F14: "F14", kVK_F15: "F15",
        kVK_F16: "F16", kVK_F17: "F17", kVK_F18: "F18", kVK_F19: "F19", kVK_F20: "F20",
    ]
}
