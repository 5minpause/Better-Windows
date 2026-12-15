import AppKit

struct Display {
    let screen: NSScreen
    let visibleFrame: CGRect

    static func all() -> [Display] {
        guard let primaryHeight = NSScreen.screens.first?.frame.height else { return [] }
        return NSScreen.screens.map {
            Display(screen: $0, visibleFrame: ScreenSpace.flipped($0.visibleFrame, primaryHeight: primaryHeight))
        }
    }

    static func containing(_ frame: CGRect, among displays: [Display]) -> Display? {
        Layout.area(containing: frame, among: displays.map(\.visibleFrame))
            .flatMap { area in displays.first { $0.visibleFrame == area } }
    }
}
