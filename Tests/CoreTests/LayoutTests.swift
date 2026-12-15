import CoreGraphics
import Testing
@testable import BetterWindowsCore

struct LayoutTests {
    let area = CGRect(x: 0, y: 25, width: 1512, height: 920)

    @Test func halves() {
        #expect(Layout.half(.left, of: area) == CGRect(x: 0, y: 25, width: 756, height: 920))
        #expect(Layout.half(.right, of: area) == CGRect(x: 756, y: 25, width: 756, height: 920))
        #expect(Layout.half(.up, of: area) == CGRect(x: 0, y: 25, width: 1512, height: 460))
        #expect(Layout.half(.down, of: area) == CGRect(x: 0, y: 485, width: 1512, height: 460))
    }

    @Test func oddSizedHalvesStayInsideArea() {
        let odd = CGRect(x: 0, y: 0, width: 1001, height: 701)
        let right = Layout.half(.right, of: odd)
        let down = Layout.half(.down, of: odd)
        #expect(right.maxX == odd.maxX)
        #expect(down.maxY == odd.maxY)
    }

    @Test func quarterIsIndependentOfKeyOrder() {
        let expected = CGRect(x: 0, y: 25, width: 756, height: 460)
        #expect(Layout.frame(for: .quarter(.left, .up), in: area) == expected)
        #expect(Layout.frame(for: .quarter(.up, .left), in: area) == expected)
        #expect(Layout.frame(for: .quarter(.right, .down), in: area) == CGRect(x: 756, y: 485, width: 756, height: 460))
    }

    @Test func nudgeMovesWithoutResizing() {
        let frame = CGRect(x: 100, y: 100, width: 400, height: 300)
        #expect(Layout.nudged(frame, toward: .left, by: 10) == CGRect(x: 90, y: 100, width: 400, height: 300))
        #expect(Layout.nudged(frame, toward: .right, by: 10) == CGRect(x: 110, y: 100, width: 400, height: 300))
        #expect(Layout.nudged(frame, toward: .up, by: 10) == CGRect(x: 100, y: 90, width: 400, height: 300))
        #expect(Layout.nudged(frame, toward: .down, by: 10) == CGRect(x: 100, y: 110, width: 400, height: 300))
    }

    @Test func centeredKeepsSize() {
        let frame = CGRect(x: 10, y: 40, width: 800, height: 600)
        #expect(Layout.centered(frame, in: area) == CGRect(x: 356, y: 185, width: 800, height: 600))
    }

    @Test func centeredShrinksOversizedWindow() {
        let frame = CGRect(x: 0, y: 0, width: 3000, height: 2000)
        #expect(Layout.centered(frame, in: area) == area)
    }

    @Test func transferKeepsRelativePlacement() {
        let laptop = CGRect(x: 0, y: 25, width: 1512, height: 920)
        let external = CGRect(x: 1512, y: -200, width: 2560, height: 1415)
        let leftHalf = Layout.half(.left, of: laptop)
        #expect(Layout.transfer(leftHalf, from: laptop, to: external) == Layout.half(.left, of: external))
        #expect(Layout.transfer(laptop, from: laptop, to: external) == external)
    }

    @Test func transferClampsIntoTarget() {
        let source = CGRect(x: 0, y: 0, width: 1000, height: 1000)
        let target = CGRect(x: 1000, y: 0, width: 1000, height: 1000)
        let overhanging = CGRect(x: 900, y: -50, width: 300, height: 300)
        let moved = Layout.transfer(overhanging, from: source, to: target)
        #expect(target.contains(moved))
        #expect(moved.size == CGSize(width: 300, height: 300))
    }

    @Test func areaContainingPrefersLargestOverlap() {
        let left = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let right = CGRect(x: 1000, y: 0, width: 1000, height: 800)
        let mostlyRight = CGRect(x: 900, y: 100, width: 600, height: 400)
        #expect(Layout.area(containing: mostlyRight, among: [left, right]) == right)
    }

    @Test func areaContainingFallsBackToNearest() {
        let left = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let right = CGRect(x: 1000, y: 0, width: 1000, height: 800)
        let offscreen = CGRect(x: 2500, y: 100, width: 300, height: 300)
        #expect(Layout.area(containing: offscreen, among: [left, right]) == right)
    }

    @Test func neighborsSideBySide() {
        let left = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let middle = CGRect(x: 1000, y: -100, width: 1200, height: 1000)
        let right = CGRect(x: 2200, y: 0, width: 1000, height: 800)
        let all = [left, middle, right]
        #expect(Layout.neighbor(of: middle, toward: .left, among: all) == left)
        #expect(Layout.neighbor(of: middle, toward: .right, among: all) == right)
        #expect(Layout.neighbor(of: left, toward: .right, among: all) == middle)
        #expect(Layout.neighbor(of: right, toward: .right, among: all) == nil)
        #expect(Layout.neighbor(of: middle, toward: .up, among: all) == nil)
    }

    @Test func neighborsStacked() {
        let laptop = CGRect(x: 0, y: 0, width: 1512, height: 945)
        let above = CGRect(x: -500, y: -1440, width: 2560, height: 1440)
        #expect(Layout.neighbor(of: laptop, toward: .up, among: [laptop, above]) == above)
        #expect(Layout.neighbor(of: above, toward: .down, among: [laptop, above]) == laptop)
    }

    @Test func neighborPrefersAlignedDisplay() {
        let source = CGRect(x: 0, y: 0, width: 1000, height: 1000)
        let aligned = CGRect(x: 1600, y: 0, width: 1000, height: 1000)
        let diagonal = CGRect(x: 1000, y: 900, width: 1000, height: 1000)
        #expect(Layout.neighbor(of: source, toward: .right, among: [source, aligned, diagonal]) == aligned)
    }

    @Test func approximateEquality() {
        let frame = CGRect(x: 0, y: 25, width: 1512, height: 920)
        #expect(Layout.approximatelyEqual(frame, frame.insetBy(dx: 1, dy: 1)))
        #expect(!Layout.approximatelyEqual(frame, frame.insetBy(dx: 5, dy: 0)))
    }

    @Test func flipsCocoaToTopLeftCoordinates() {
        let primaryHeight: CGFloat = 982
        let menuBarless = CGRect(x: 0, y: 0, width: 1512, height: 957)
        #expect(ScreenSpace.flipped(menuBarless, primaryHeight: primaryHeight) == CGRect(x: 0, y: 25, width: 1512, height: 957))
        let above = CGRect(x: 0, y: 982, width: 2560, height: 1440)
        #expect(ScreenSpace.flipped(above, primaryHeight: primaryHeight) == CGRect(x: 0, y: -1440, width: 2560, height: 1440))
    }
}
