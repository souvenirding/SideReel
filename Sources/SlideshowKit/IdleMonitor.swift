import AppKit
import CoreGraphics

public final class IdleMonitor {
    private var timer: Timer?
    private var armed = true
    public var onIdle: (() -> Void)?

    public init() {}

    public func start(threshold: TimeInterval) {
        stop()
        armed = true
        let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            let idle = Self.systemIdleTime()
            if idle < threshold {
                self.armed = true
            } else if self.armed {
                self.armed = false
                self.onIdle?()
            }
        }
        t.tolerance = 0.5
        timer = t
    }

    /// 解锁（尤其 Touch ID）不会重置系统闲置计时，先解除触发，等真实用户活动把闲置降下来再重新武装
    public func suppressUntilActivity() {
        armed = false
    }

    public func stop() {
        timer?.invalidate()
        timer = nil
    }

    public static func systemIdleTime() -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: CGEventType(rawValue: 0xFFFFFFFF)!
        )
    }
}