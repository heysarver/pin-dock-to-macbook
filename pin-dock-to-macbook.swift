#!/usr/bin/swift
import CoreGraphics
import Foundation

struct Config {
    let interval: TimeInterval
    let bottomGuardPoints: CGFloat
    let liftPoints: CGFloat
    let verbose: Bool
}

let env = ProcessInfo.processInfo.environment
let config = Config(
    interval: TimeInterval(env["DOCK_PIN_INTERVAL"] ?? "0.04") ?? 0.04,
    bottomGuardPoints: CGFloat(Double(env["DOCK_PIN_GUARD_POINTS"] ?? "3") ?? 3),
    liftPoints: CGFloat(Double(env["DOCK_PIN_LIFT_POINTS"] ?? "16") ?? 16),
    verbose: env["DOCK_PIN_VERBOSE"] == "1"
)

func activeDisplays() -> [CGDirectDisplayID] {
    var count: UInt32 = 0
    CGGetActiveDisplayList(0, nil, &count)

    var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
    CGGetActiveDisplayList(count, &displays, &count)
    return Array(displays.prefix(Int(count)))
}

func builtInDisplayID(from displays: [CGDirectDisplayID]) -> CGDirectDisplayID? {
    displays.first { CGDisplayIsBuiltin($0) != 0 }
}

func currentMouseLocation() -> CGPoint? {
    CGEvent(source: nil)?.location
}

func isMouseButtonDown() -> Bool {
    let state = CGEventSourceStateID.combinedSessionState
    return CGEventSource.buttonState(state, button: .left)
        || CGEventSource.buttonState(state, button: .right)
        || CGEventSource.buttonState(state, button: .center)
}

func log(_ message: String) {
    if config.verbose {
        fputs("[pin-dock-to-macbook] \(message)\n", stderr)
    }
}

log("started; guard=\(config.bottomGuardPoints), lift=\(config.liftPoints), interval=\(config.interval)")

while true {
    autoreleasepool {
        // Let bottom-edge window resizing and dragging pass through untouched.
        if isMouseButtonDown() {
            Thread.sleep(forTimeInterval: config.interval)
            return
        }

        let displays = activeDisplays()
        guard let builtIn = builtInDisplayID(from: displays),
              let location = currentMouseLocation()
        else {
            Thread.sleep(forTimeInterval: config.interval)
            return
        }

        for display in displays where display != builtIn {
            let rect = CGDisplayBounds(display)
            guard rect.contains(location) else { continue }

            let bottomY = rect.origin.y + rect.height
            let distanceFromBottom = bottomY - location.y

            if distanceFromBottom >= 0 && distanceFromBottom <= config.bottomGuardPoints {
                let liftedY = max(rect.origin.y, bottomY - config.liftPoints)
                let lifted = CGPoint(x: location.x, y: liftedY)
                CGWarpMouseCursorPosition(lifted)
                CGAssociateMouseAndMouseCursorPosition(boolean_t(1))
                log("lifted cursor from display \(display) y=\(location.y) to y=\(liftedY)")
                break
            }
        }
    }

    Thread.sleep(forTimeInterval: config.interval)
}
