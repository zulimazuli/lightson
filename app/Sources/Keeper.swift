import CoreGraphics
import Foundation
import IOKit
import IOKit.pwr_mgt

/// Native equivalent of lightson.sh: power assertions instead of `caffeinate`,
/// and a zero-pixel mouse move once the Mac has been idle for `idleLimit` seconds.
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

    /// Seconds since the last user input, from the IOHIDSystem idle timer.
    static func idleSeconds() -> TimeInterval {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOHIDSystem"))
        guard service != 0 else { return 0 }
        defer { IOObjectRelease(service) }

        guard let value = IORegistryEntryCreateCFProperty(
            service, "HIDIdleTime" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue(),
            let nanoseconds = (value as? NSNumber)?.uint64Value
        else { return 0 }
        return TimeInterval(nanoseconds) / 1_000_000_000
    }

    /// Posts a mouse move to the current cursor position. Invisible, but it resets
    /// the idle timer. Needs Accessibility permission, otherwise macOS drops it.
    static func nudge() {
        guard let position = CGEvent(source: nil)?.location,
              let event = CGEvent(
                mouseEventSource: nil, mouseType: .mouseMoved,
                mouseCursorPosition: position, mouseButton: .left)
        else { return }
        event.post(tap: .cghidEventTap)
    }

    /// Whether macOS lets this app post input events (listed under Accessibility).
    static var canNudge: Bool { CGPreflightPostEventAccess() }

    /// Shows the system permission prompt if access is not granted yet.
    static func requestNudgePermission() {
        _ = CGRequestPostEventAccess()
    }
}
