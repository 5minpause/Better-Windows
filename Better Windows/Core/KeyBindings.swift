import Carbon.HIToolbox
import CoreGraphics

enum ModeCommand: Equatable, Sendable {
    case place(Direction)
    case nudge(Direction)
    case moveToDisplay(Direction)
    case toggleMaximize
    case center
    case restore
    case dismiss

    var repeats: Bool {
        if case .nudge = self { true } else { false }
    }
}

enum KeyBindings {
    private static let relevantFlags: CGEventFlags = [.maskCommand, .maskAlternate, .maskControl, .maskShift]

    static func command(keyCode: Int, flags: CGEventFlags) -> ModeCommand? {
        let modifiers = flags.intersection(relevantFlags)
        if let direction = direction(for: keyCode) {
            switch modifiers {
            case []: return .nudge(direction)
            case .maskCommand: return .place(direction)
            case .maskAlternate: return .moveToDisplay(direction)
            default: return nil
            }
        }
        guard modifiers.isEmpty else { return nil }
        return switch keyCode {
        case kVK_Return, kVK_ANSI_KeypadEnter: .toggleMaximize
        case kVK_Space: .center
        case kVK_Delete, kVK_ForwardDelete: .restore
        case kVK_Escape: .dismiss
        default: nil
        }
    }

    private static func direction(for keyCode: Int) -> Direction? {
        switch keyCode {
        case kVK_LeftArrow: .left
        case kVK_RightArrow: .right
        case kVK_UpArrow: .up
        case kVK_DownArrow: .down
        default: nil
        }
    }
}
