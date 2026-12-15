import Carbon.HIToolbox
import CoreGraphics
import Testing
@testable import BetterWindowsCore

struct HalfSequenceTests {
    @Test func singlePressIsHalf() {
        var sequence = HalfSequence()
        #expect(sequence.resolve(.left, at: 0) == .half(.left))
    }

    @Test func quickPerpendicularPressIsQuarter() {
        var sequence = HalfSequence()
        _ = sequence.resolve(.left, at: 0)
        #expect(sequence.resolve(.up, at: 0.2) == .quarter(.left, .up))
    }

    @Test func slowPerpendicularPressIsHalf() {
        var sequence = HalfSequence()
        _ = sequence.resolve(.left, at: 0)
        #expect(sequence.resolve(.up, at: 1) == .half(.up))
    }

    @Test func sameAxisPressIsHalf() {
        var sequence = HalfSequence()
        _ = sequence.resolve(.left, at: 0)
        #expect(sequence.resolve(.right, at: 0.1) == .half(.right))
    }

    @Test func quarterCanBeWalkedAround() {
        var sequence = HalfSequence()
        _ = sequence.resolve(.left, at: 0)
        _ = sequence.resolve(.up, at: 0.1)
        #expect(sequence.resolve(.right, at: 0.2) == .quarter(.up, .right))
    }

    @Test func resetForgetsLastPress() {
        var sequence = HalfSequence()
        _ = sequence.resolve(.left, at: 0)
        sequence.reset()
        #expect(sequence.resolve(.up, at: 0.1) == .half(.up))
    }
}

struct KeyBindingsTests {
    @Test func commandArrowsPlace() {
        #expect(KeyBindings.command(keyCode: kVK_LeftArrow, flags: .maskCommand) == .place(.left))
        #expect(KeyBindings.command(keyCode: kVK_DownArrow, flags: [.maskCommand, .maskNumericPad, .maskSecondaryFn]) == .place(.down))
    }

    @Test func plainArrowsNudge() {
        #expect(KeyBindings.command(keyCode: kVK_LeftArrow, flags: []) == .nudge(.left))
        #expect(KeyBindings.command(keyCode: kVK_UpArrow, flags: [.maskNumericPad, .maskSecondaryFn]) == .nudge(.up))
        #expect(KeyBindings.command(keyCode: kVK_UpArrow, flags: .maskShift) == nil)
    }

    @Test func onlyNudgeRepeats() {
        #expect(ModeCommand.nudge(.left).repeats)
        #expect(!ModeCommand.place(.left).repeats)
        #expect(!ModeCommand.moveToDisplay(.left).repeats)
    }

    @Test func optionArrowsMoveToDisplay() {
        #expect(KeyBindings.command(keyCode: kVK_RightArrow, flags: .maskAlternate) == .moveToDisplay(.right))
    }

    @Test func otherModifierCombinationsAreUnbound() {
        #expect(KeyBindings.command(keyCode: kVK_LeftArrow, flags: [.maskCommand, .maskAlternate]) == nil)
        #expect(KeyBindings.command(keyCode: kVK_LeftArrow, flags: [.maskCommand, .maskShift]) == nil)
        #expect(KeyBindings.command(keyCode: kVK_Return, flags: .maskCommand) == nil)
    }

    @Test func plainKeys() {
        #expect(KeyBindings.command(keyCode: kVK_Return, flags: []) == .toggleMaximize)
        #expect(KeyBindings.command(keyCode: kVK_Space, flags: []) == .center)
        #expect(KeyBindings.command(keyCode: kVK_Delete, flags: []) == .restore)
        #expect(KeyBindings.command(keyCode: kVK_Escape, flags: []) == .dismiss)
        #expect(KeyBindings.command(keyCode: kVK_ANSI_A, flags: []) == nil)
    }
}

struct FrameHistoryTests {
    let original = CGRect(x: 10, y: 10, width: 500, height: 400)

    @Test func keepsFirstFrameOnly() {
        var history = FrameHistory<Int>()
        history.remember(original, for: 1)
        history.remember(.zero, for: 1)
        #expect(history.take(1) == original)
        #expect(history.take(1) == nil)
    }

    @Test func tracksMaximizedFrame() {
        var history = FrameHistory<Int>()
        let maximized = CGRect(x: 0, y: 25, width: 1512, height: 920)
        history.markMaximized(maximized, for: 1)
        #expect(history[1] == nil)
        history.remember(original, for: 1)
        history.markMaximized(maximized, for: 1)
        #expect(history[1] == .init(original: original, maximized: maximized))
    }

    @Test func pruneDropsDeadKeys() {
        var history = FrameHistory<Int>()
        history.remember(original, for: 1)
        history.remember(original, for: 2)
        history.prune { $0 == 2 }
        #expect(history[1] == nil)
        #expect(history[2] != nil)
    }
}
