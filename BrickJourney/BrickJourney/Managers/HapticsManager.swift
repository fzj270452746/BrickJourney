import UIKit

/// Wraps UIKit haptic feedback so gameplay code can respect the player's settings.
final class HapticsManager {
    static let shared = HapticsManager()

    private init() {}

    /// Plays an impact haptic when haptics are enabled.
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle, settings: SettingsManager) {
        guard settings.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    /// Plays a notification haptic when haptics are enabled.
    func notify(_ type: UINotificationFeedbackGenerator.FeedbackType, settings: SettingsManager) {
        guard settings.hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}
