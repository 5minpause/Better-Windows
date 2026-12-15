import Foundation

struct HalfSequence {
    let window: TimeInterval
    private var last: (direction: Direction, time: TimeInterval)?

    init(window: TimeInterval = 0.4) {
        self.window = window
    }

    mutating func resolve(_ direction: Direction, at time: TimeInterval) -> Placement {
        defer { last = (direction, time) }
        guard let last,
              time - last.time <= window,
              last.direction.isHorizontal != direction.isHorizontal
        else { return .half(direction) }
        return .quarter(last.direction, direction)
    }

    mutating func reset() {
        last = nil
    }
}
