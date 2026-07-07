import Foundation
import Combine

/// Stores player preferences for sound, music, and haptic feedback.
final class SettingsManager: ObservableObject {
    private enum Keys {
        static let soundEffects = "brickJourney.soundEffects"
        static let music = "brickJourney.music"
        static let haptics = "brickJourney.haptics"
        static let hasDefaults = "brickJourney.hasDefaults"
    }

    @Published var soundEffectsEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEffectsEnabled, forKey: Keys.soundEffects) }
    }

    @Published var musicEnabled: Bool {
        didSet { UserDefaults.standard.set(musicEnabled, forKey: Keys.music) }
    }

    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Keys.haptics) }
    }

    /// Loads settings from UserDefaults and creates privacy-safe defaults on first launch.
    init() {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: Keys.hasDefaults) == false {
            defaults.set(true, forKey: Keys.soundEffects)
            defaults.set(true, forKey: Keys.music)
            defaults.set(true, forKey: Keys.haptics)
            defaults.set(true, forKey: Keys.hasDefaults)
        }

        soundEffectsEnabled = defaults.bool(forKey: Keys.soundEffects)
        musicEnabled = defaults.bool(forKey: Keys.music)
        hapticsEnabled = defaults.bool(forKey: Keys.haptics)
    }
}
