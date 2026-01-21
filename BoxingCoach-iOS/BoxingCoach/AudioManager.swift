import AVFoundation

class AudioManager {
    static let shared = AudioManager()

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    // Generate a tone with specified frequency and duration
    private func generateTone(frequency: Double, duration: Double, volume: Float = 0.5) -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let frameCount = AVAudioFrameCount(sampleRate * duration)

        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }

        buffer.frameLength = frameCount

        let angularFrequency = 2.0 * Double.pi * frequency

        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            // Apply envelope to avoid clicks
            let envelope = min(1.0, min(time * 50, (duration - time) * 50))
            channelData[frame] = Float(sin(angularFrequency * time) * envelope) * volume
        }

        return buffer
    }

    private func playTones(_ tones: [(frequency: Double, duration: Double)], volume: Float = 0.5) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let engine = AVAudioEngine()
            let playerNode = AVAudioPlayerNode()

            engine.attach(playerNode)

            let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
            engine.connect(playerNode, to: engine.mainMixerNode, format: format)

            do {
                try engine.start()
                playerNode.play()

                var scheduleTime: AVAudioFramePosition = 0

                for tone in tones {
                    if let buffer = self?.generateTone(frequency: tone.frequency, duration: tone.duration, volume: volume) {
                        let sampleTime = AVAudioTime(sampleTime: scheduleTime, atRate: 44100)
                        playerNode.scheduleBuffer(buffer, at: sampleTime, options: [], completionHandler: nil)
                        scheduleTime += AVAudioFramePosition(buffer.frameLength)
                    }
                }

                // Wait for playback to complete
                let totalDuration = tones.reduce(0) { $0 + $1.duration }
                Thread.sleep(forTimeInterval: totalDuration + 0.1)

                engine.stop()
            } catch {
                print("Audio engine error: \(error)")
            }
        }
    }

    // Round start - energetic triple beep
    func playRoundStart() {
        playTones([
            (880, 0.1),
            (880, 0.1),
            (1100, 0.15)
        ], volume: 0.6)
    }

    // Round end - deflating double beep
    func playRoundEnd() {
        playTones([
            (440, 0.15),
            (330, 0.2)
        ], volume: 0.5)
    }

    // Combo change - subtle chirp
    func playComboChange() {
        playTones([
            (660, 0.08)
        ], volume: 0.3)
    }

    // Countdown beep
    func playCountdown() {
        playTones([
            (550, 0.1)
        ], volume: 0.4)
    }

    // Workout complete - victory fanfare
    func playWorkoutComplete() {
        playTones([
            (523, 0.15),
            (659, 0.15),
            (784, 0.15),
            (1047, 0.3)
        ], volume: 0.6)
    }

    // Get ready beep
    func playGetReady() {
        playTones([
            (660, 0.15),
            (660, 0.15),
            (880, 0.2)
        ], volume: 0.5)
    }
}
