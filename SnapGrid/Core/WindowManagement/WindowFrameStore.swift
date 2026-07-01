import Foundation

/// In-memory store of the original (pre-snap) frame for windows so the user can
/// restore them with the `restore` action. Keys are stable per-window identifiers
/// provided by `ActiveWindowProvider` (PID + AX window identifier).
public final class WindowFrameStore {
    public static let shared = WindowFrameStore()

    private var storage: [String: ScreenRect] = [:]
    private let queue = DispatchQueue(label: "com.williamcachamwri.snapgrid.framestore")

    private init() {}

    /// Records `frame` as the restore target for the given window identifier.
    public func store(_ frame: ScreenRect, for windowID: String) {
        queue.sync {
            storage[windowID] = frame
        }
    }

    /// Returns and keeps the stored frame for `windowID`, or `nil` if none.
    public func frame(for windowID: String) -> ScreenRect? {
        queue.sync {
            storage[windowID]
        }
    }

    /// Removes the stored frame for `windowID`.
    public func clear(for windowID: String) {
        queue.sync {
            storage.removeValue(forKey: windowID)
        }
    }

    /// Removes every stored frame.
    public func clearAll() {
        queue.sync {
            storage.removeAll()
        }
    }

    /// Number of windows with a restorable frame (useful for diagnostics).
    public var count: Int {
        queue.sync { storage.count }
    }
}
