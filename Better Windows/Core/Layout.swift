import CoreGraphics

enum Direction: Sendable, CaseIterable {
    case left, right, up, down

    var isHorizontal: Bool { self == .left || self == .right }
}

enum Placement: Equatable, Sendable {
    case half(Direction)
    case quarter(Direction, Direction)
}

enum Layout {
    static func frame(for placement: Placement, in area: CGRect) -> CGRect {
        switch placement {
        case .half(let direction):
            half(direction, of: area)
        case .quarter(let first, let second):
            half(first, of: area).intersection(half(second, of: area))
        }
    }

    static func half(_ direction: Direction, of area: CGRect) -> CGRect {
        let width = (area.width / 2).rounded(.down)
        let height = (area.height / 2).rounded(.down)
        return switch direction {
        case .left: CGRect(x: area.minX, y: area.minY, width: width, height: area.height)
        case .right: CGRect(x: area.maxX - width, y: area.minY, width: width, height: area.height)
        case .up: CGRect(x: area.minX, y: area.minY, width: area.width, height: height)
        case .down: CGRect(x: area.minX, y: area.maxY - height, width: area.width, height: height)
        }
    }

    static func nudged(_ frame: CGRect, toward direction: Direction, by distance: CGFloat) -> CGRect {
        switch direction {
        case .left: frame.offsetBy(dx: -distance, dy: 0)
        case .right: frame.offsetBy(dx: distance, dy: 0)
        case .up: frame.offsetBy(dx: 0, dy: -distance)
        case .down: frame.offsetBy(dx: 0, dy: distance)
        }
    }

    static func centered(_ frame: CGRect, in area: CGRect) -> CGRect {
        let width = min(frame.width, area.width)
        let height = min(frame.height, area.height)
        return CGRect(
            x: (area.midX - width / 2).rounded(),
            y: (area.midY - height / 2).rounded(),
            width: width,
            height: height
        )
    }

    static func transfer(_ frame: CGRect, from source: CGRect, to target: CGRect) -> CGRect {
        let scaleX = target.width / source.width
        let scaleY = target.height / source.height
        let moved = CGRect(
            x: target.minX + (frame.minX - source.minX) * scaleX,
            y: target.minY + (frame.minY - source.minY) * scaleY,
            width: frame.width * scaleX,
            height: frame.height * scaleY
        )
        return clamped(moved.integral, to: target)
    }

    static func clamped(_ frame: CGRect, to area: CGRect) -> CGRect {
        let width = min(frame.width, area.width)
        let height = min(frame.height, area.height)
        return CGRect(
            x: min(max(frame.minX, area.minX), area.maxX - width),
            y: min(max(frame.minY, area.minY), area.maxY - height),
            width: width,
            height: height
        )
    }

    static func area(containing frame: CGRect, among areas: [CGRect]) -> CGRect? {
        let overlapping = areas
            .map { ($0, $0.intersection(frame)) }
            .filter { !$0.1.isNull }
            .max { $0.1.width * $0.1.height < $1.1.width * $1.1.height }
        if let overlapping {
            return overlapping.0
        }
        return areas.min { distance(frame, $0) < distance(frame, $1) }
    }

    static func neighbor(of source: CGRect, toward direction: Direction, among areas: [CGRect]) -> CGRect? {
        areas
            .filter { $0 != source }
            .compactMap { candidate -> (CGRect, CGFloat)? in
                let dx = candidate.midX - source.midX
                let dy = candidate.midY - source.midY
                let (along, across): (CGFloat, CGFloat) = switch direction {
                case .left: (-dx, dy)
                case .right: (dx, dy)
                case .up: (-dy, dx)
                case .down: (dy, dx)
                }
                guard along > 0 else { return nil }
                return (candidate, along + 2 * abs(across))
            }
            .min { $0.1 < $1.1 }?
            .0
    }

    static func approximatelyEqual(_ a: CGRect, _ b: CGRect, tolerance: CGFloat = 2) -> Bool {
        abs(a.minX - b.minX) <= tolerance
            && abs(a.minY - b.minY) <= tolerance
            && abs(a.width - b.width) <= tolerance
            && abs(a.height - b.height) <= tolerance
    }

    private static func distance(_ a: CGRect, _ b: CGRect) -> CGFloat {
        hypot(a.midX - b.midX, a.midY - b.midY)
    }
}
