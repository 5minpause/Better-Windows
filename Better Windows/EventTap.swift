import CoreGraphics

final class EventTap {
    nonisolated enum Decision {
        case pass
        case consume
    }

    private let handler: (CGEventType, CGEvent) -> Decision
    private var port: CFMachPort?
    private var source: CFRunLoopSource?

    init?(events: [CGEventType], handler: @escaping (CGEventType, CGEvent) -> Decision) {
        self.handler = handler
        let mask = events.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: eventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return nil }
        self.port = port
        source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
    }

    func stop() {
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        if let port {
            CGEvent.tapEnable(tap: port, enable: false)
            CFMachPortInvalidate(port)
        }
        source = nil
        port = nil
    }

    fileprivate func handle(_ type: CGEventType, _ event: CGEvent) -> Decision {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let port {
                CGEvent.tapEnable(tap: port, enable: true)
            }
            return .pass
        }
        return handler(type, event)
    }
}

nonisolated private func eventTapCallback(
    _: CGEventTapProxy,
    _ type: CGEventType,
    _ event: CGEvent,
    _ refcon: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let refcon else { return Unmanaged.passUnretained(event) }
    let tap = Unmanaged<EventTap>.fromOpaque(refcon).takeUnretainedValue()
    nonisolated(unsafe) let event = event
    let decision = MainActor.assumeIsolated { tap.handle(type, event) }
    return decision == .consume ? nil : Unmanaged.passUnretained(event)
}
