import AppKit
import Sparkle

/// Wraps Sparkle's standard updater so the rest of the app (menu + Settings)
/// does not depend on Sparkle types directly. Implements
/// `SPUUpdaterDelegate.feedURLString(for:)` to support a future beta channel.
public final class SparkleUpdaterController: NSObject, SPUUpdaterDelegate {
    public static let shared = SparkleUpdaterController()

    /// Base appcast URL (also mirrored in Info.plist `SUFeedURL`).
    public static let stableFeedURL = "https://williamcachamwri.github.io/SnapGrid/appcast.xml"
    /// Optional separate beta feed. `nil` means the stable feed is reused.
    public static let betaFeedURL: String? = nil

    private var updaterController: SPUStandardUpdaterController?

    public override init() {
        super.init()
    }

    /// Lazily creates and starts the Sparkle updater the first time it is needed.
    public func start() {
        guard updaterController == nil else { return }
        updaterController = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: self,
            userDriverDelegate: nil
        )
    }

    public var updater: SPUUpdater? {
        start()
        return updaterController?.updater
    }

    // MARK: - Actions

    public func checkForUpdates(_ sender: Any? = nil) {
        start()
        updaterController?.checkForUpdates(sender)
    }

    public var canCheckForUpdates: Bool {
        updater?.canCheckForUpdates ?? false
    }

    public var automaticallyChecksForUpdates: Bool {
        get { updater?.automaticallyChecksForUpdates ?? false }
        set { updater?.automaticallyChecksForUpdates = newValue }
    }

    // MARK: - Versions

    public var marketingVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
    }

    public var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
    }

    public var versionString: String {
        "\(marketingVersion) (\(buildNumber))"
    }

    // MARK: - SPUUpdaterDelegate

    public func feedURLString(for updater: SPUUpdater) -> String? {
        // Channel selection is driven by the stored preference.
        let channel = SettingsStore().updateChannel
        switch channel {
        case .beta:
            return Self.betaFeedURL ?? Self.stableFeedURL
        case .stable:
            return Self.stableFeedURL
        }
    }
}
