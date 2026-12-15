import CoreGraphics

struct FrameHistory<Key: Hashable> {
    struct Entry: Equatable {
        var original: CGRect
        var maximized: CGRect?
    }

    private(set) var entries: [Key: Entry] = [:]

    subscript(key: Key) -> Entry? {
        entries[key]
    }

    mutating func remember(_ frame: CGRect, for key: Key) {
        if entries[key] == nil {
            entries[key] = Entry(original: frame)
        }
    }

    mutating func markMaximized(_ frame: CGRect?, for key: Key) {
        entries[key]?.maximized = frame
    }

    mutating func take(_ key: Key) -> CGRect? {
        entries.removeValue(forKey: key)?.original
    }

    mutating func prune(keeping isAlive: (Key) -> Bool) {
        entries = entries.filter { isAlive($0.key) }
    }
}
