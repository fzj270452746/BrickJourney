import AudioToolbox
import AVFoundation
import Foundation

/// 管理游戏音效和 `newaa.m4a` 循环背景音乐。
final class SoundManager {
    static let shared = SoundManager()

    private var audioPlayer: AVAudioPlayer?
    private var effectPlayer: AVAudioPlayer?

    private init() {}

    /// 在音效开启时播放游戏反馈音。
    func playEffect(_ effect: Effect, settings: SettingsManager) {
        guard settings.soundEffectsEnabled else { return }
        if effect == .gameOver {
            playGameOverMelody()
            return
        }

        AudioServicesPlaySystemSound(effect.systemSoundID)
    }

    /// 在音乐开启时循环播放打包进应用的背景音乐资源。
    func startMusic(settings: SettingsManager) {
        guard settings.musicEnabled, audioPlayer == nil else { return }
        configureAudioSession()
        guard let url = Bundle.main.url(forResource: "newaa", withExtension: "m4a"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }

        audioPlayer = player
        audioPlayer?.numberOfLoops = -1
        audioPlayer?.volume = 0.45
        audioPlayer?.prepareToPlay()
        audioPlayer?.play()
    }

    /// 停止当前背景音乐。
    func stopMusic() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    /// 配置音频会话，让背景音乐遵循系统静音开关并可与其他音频混合。
    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// 播放更柔和的游戏结束短旋律。
    private func playGameOverMelody() {
        configureAudioSession()
        let notes = [
            MelodyNote(frequency: 659.25, duration: 0.16),
            MelodyNote(frequency: 523.25, duration: 0.18),
            MelodyNote(frequency: 392.00, duration: 0.22),
            MelodyNote(frequency: 329.63, duration: 0.36)
        ]
        effectPlayer = createMelodyPlayer(notes: notes, volume: 0.34)
        effectPlayer?.prepareToPlay()
        effectPlayer?.play()
    }

    /// 创建一个简短的正弦波旋律，避免额外引入音效素材。
    private func createMelodyPlayer(notes: [MelodyNote], volume: Double) -> AVAudioPlayer? {
        let sampleRate = 44_100.0
        let melodySamples = notes.flatMap { samples(for: $0, sampleRate: sampleRate, volume: volume) }
        var data = Data()
        let headerSize = 44
        let byteRate = Int(sampleRate) * 2
        let blockAlign = 2
        let dataSize = melodySamples.count * 2

        data.append("RIFF".data(using: .ascii)!)
        data.append(UInt32(headerSize + dataSize - 8).littleEndianData)
        data.append("WAVEfmt ".data(using: .ascii)!)
        data.append(UInt32(16).littleEndianData)
        data.append(UInt16(1).littleEndianData)
        data.append(UInt16(1).littleEndianData)
        data.append(UInt32(sampleRate).littleEndianData)
        data.append(UInt32(byteRate).littleEndianData)
        data.append(UInt16(blockAlign).littleEndianData)
        data.append(UInt16(16).littleEndianData)
        data.append("data".data(using: .ascii)!)
        data.append(UInt32(dataSize).littleEndianData)
        melodySamples.forEach { data.append($0.littleEndianData) }

        return try? AVAudioPlayer(data: data)
    }

    /// 为单个音符生成带淡入淡出的采样数据。
    private func samples(for note: MelodyNote, sampleRate: Double, volume: Double) -> [Int16] {
        let sampleCount = Int(sampleRate * note.duration)
        return (0..<sampleCount).map { index in
            let progress = Double(index) / Double(max(sampleCount - 1, 1))
            let phase = Double(index) / sampleRate * note.frequency * 2.0 * Double.pi
            let attack = min(progress / 0.12, 1.0)
            let release = min((1.0 - progress) / 0.35, 1.0)
            let envelope = max(0.0, min(attack, release))
            return Int16(sin(phase) * 12_000.0 * volume * envelope)
        }
    }
}

extension SoundManager {
    /// 定义游戏中使用的小音效类型。
    enum Effect: Equatable {
        case tile
        case powerUp
        case lifeLost
        case levelComplete
        case gameOver

        var systemSoundID: SystemSoundID {
            switch self {
            case .tile:
                return 1104
            case .powerUp:
                return 1057
            case .lifeLost:
                return 1006
            case .levelComplete:
                return 1025
            case .gameOver:
                return 1005
            }
        }
    }
}

private extension SoundManager {
    /// 表示自生成旋律里的一个音符。
    struct MelodyNote {
        let frequency: Double
        let duration: Double
    }
}

private extension FixedWidthInteger {
    /// 将固定宽度整数编码为 WAV 需要的小端序数据。
    var littleEndianData: Data {
        var value = littleEndian
        return Data(bytes: &value, count: MemoryLayout<Self>.size)
    }
}

