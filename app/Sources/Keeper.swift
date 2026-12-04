import CoreGraphics
import Foundation
import IOKit
import IOKit.pwr_mgt

/// Native equivalent of lightson.sh: power assertions instead of `caffeinate`,
/// and a 1-pixel mouse move (there and back) once the Mac has been idle for `idleLimit` seconds.
final class Keeper {
    private(set) var isActive = false
    private(set) var lastNudge: Date?

    var idleLimit: TimeInterval
    var interval: TimeInterval

    private var assertions: [IOPMAssertionID] = []
    private var timer: Timer?

    init(idleLimit: TimeInterval, interval: TimeInterval) {
        self.idleLimit = idleLimit
        self.interval = interval
    }

    func start() {
        guard !isActive else { return }

        // Same effect as `caffeinate -di`. The kernel drops these if the app dies.
        let types = [
            kIOPMAssertionTypePreventUserIdleDisplaySleep,
            kIOPMAssertionTypePreventUserIdleSystemSleep,
        ]
        for type in types {
            var id = IOPMAssertionID(0)
            let result = IOPMAssertionCreateWithName(
                type as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "LightsOn is keeping the Mac awake" as CFString,
                &id)
            if result == kIOReturnSuccess { assertions.append(id) }
        }

        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            self?.tick()
        }
        timer.tolerance = 5
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        isActive = true
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        assertions.forEach { IOPMAssertionRelease($0) }
        assertions.removeAll()
        isActive = false
    }

    private func tick() {
        guard Keeper.idleSeconds() >= idleLimit else { return }
        Keeper.nudge()
        lastNudge = Date()
    }

    /// Seconds since the last user input, as apps see it (Teams, Slack and other
    /// Electron apps read this counter). `HIDIdleTime` is not enough: a synthetic
    /// event can reset it while this counter keeps running.
    static func idleSeconds() -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(
            .combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    }

    /// Moves the cursor 1 pixel and straight back. Too small and quick to notice,
    /// but it is real movement from a HID-state source, so it resets the idle
    /// counters apps read. Needs Accessibility permission, otherwise macOS drops it.
    static func nudge() {
        guard let source = CGEventSource(stateID: .hidSystemState),
              let origin = CGEvent(source: nil)?.location else { return }
        let shifted = CGPoint(x: origin.x + 1, y: origin.y)
        for point in [shifted, origin] {
            CGEvent(mouseEventSource: source, mouseType: .mouseMoved,
                    mouseCursorPosition: point, mouseButton: .left)?
                .post(tap: .cghidEventTap)
        }
    }

    /// Whether macOS lets this app post input events (listed under Accessibility).
    static var canNudge: Bool { CGPreflightPostEventAccess() }

    /// Shows the system permission prompt if access is not granted yet.
    static func requestNudgePermission() {
        _ = CGRequestPostEventAccess()
    }
}
