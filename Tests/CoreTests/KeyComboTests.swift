import Carbon.HIToolbox
import CoreGraphics
import Foundation
import Testing
@testable import BetterWindowsCore

struct KeyComboTests {
    @Test func defaultIsControlOptionM() {
        #expect(KeyCombo.default.label == "⌃⌥M")
        #expect(KeyCombo.default.modifiers.carbonFlags == controlKey | optionKey)
        #expect(KeyCombo.default.isValid)
    }

    @Test func labelOrdersModifiersLikeMacOS() {
        let combo = KeyCombo(keyCode: kVK_ANSI_W, modifiers: [.command, .shift, .option, .control], key: "W")
        #expect(combo.label == "⌃⌥⇧⌘W")
    }

    @Test func requiresCommandOrControl() {
        #expect(!KeyCombo(keyCode: kVK_ANSI_M, modifiers: [.option], key: "M").isValid)
        #expect(!KeyCombo(keyCode: kVK_ANSI_M, modifiers: [.option, .shift], key: "M").isValid)
        #expect(!KeyCombo(keyCode: kVK_ANSI_M, modifiers: [], key: "M").isValid)
        #expect(KeyCombo(keyCode: kVK_ANSI_M, modifiers: [.command], key: "M").isValid)
    }

    @Test func matchesExactModifiersOnly() {
        let combo = KeyCombo.default
        #expect(combo.matches(keyCode: kVK_ANSI_M, flags: [.maskControl, .maskAlternate]))
        #expect(combo.matches(keyCode: kVK_ANSI_M, flags: [.maskControl, .maskAlternate, .maskNumericPad, .maskSecondaryFn]))
        #expect(!combo.matches(keyCode: kVK_ANSI_M, flags: [.maskControl, .maskAlternate, .maskCommand]))
        #expect(!combo.matches(keyCode: kVK_ANSI_N, flags: [.maskControl, .maskAlternate]))
    }

    @Test func keyNames() {
        #expect(KeyCombo.keyName(for: kVK_LeftArrow, characters: "\u{F702}") == "←")
        #expect(KeyCombo.keyName(for: kVK_F5, characters: nil) == "F5")
        #expect(KeyCombo.keyName(for: kVK_ANSI_M, characters: "m") == "M")
        #expect(KeyCombo.keyName(for: kVK_ANSI_Semicolon, characters: "ö") == "Ö")
    }

    @Test func roundTripsThroughJSON() throws {
        let combo = KeyCombo(keyCode: kVK_ANSI_W, modifiers: [.command, .control], key: "W")
        let decoded = try JSONDecoder().decode(KeyCombo.self, from: JSONEncoder().encode(combo))
        #expect(decoded == combo)
    }
}
