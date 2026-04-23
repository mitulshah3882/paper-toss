import AVFoundation
import UIKit

final class SoundManager {
    static let shared = SoundManager()

    private let engine = AVAudioEngine()
    private let mixer = AVAudioMixerNode()
    private var running = false

    private init() {
        engine.attach(mixer)
        engine.connect(mixer, to: engine.mainMixerNode, format: nil)
        startIfNeeded()
    }

    private func startIfNeeded() {
        guard !running else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            running = true
        } catch {
            running = false
        }
    }

    func playMake() {
        playTwoToneDing()
    }

    func playMiss() {
        playThud()
    }

    func playCrumple() {
        playNoiseBurst()
    }

    // MARK: - Tone generation

    private func playTwoToneDing() {
        let sampleRate: Double = 44_100
        let duration: Double = 0.22
        let buffer = makeBuffer(duration: duration, sampleRate: sampleRate) { t, _ in
            let phase1 = t < 0.1 ? t : 0.1
            let phase2 = t >= 0.1 ? t - 0.1 : 0
            let f1: Double = 523.25 // C5
            let f2: Double = 659.25 // E5
            let env1 = max(0, 1 - phase1 / 0.1)
            let env2 = t >= 0.1 ? max(0, 1 - phase2 / 0.12) : 0
            let s1 = sin(2 * .pi * f1 * t) * env1 * 0.25
            let s2 = sin(2 * .pi * f2 * t) * env2 * 0.25
            return Float(s1 + s2)
        }
        schedule(buffer)
    }

    private func playThud() {
        let sampleRate: Double = 44_100
        let duration: Double = 0.18
        let buffer = makeBuffer(duration: duration, sampleRate: sampleRate) { t, _ in
            let f: Double = 90
            let env = max(0, 1 - (t / duration))
            let body = sin(2 * .pi * f * t) * env
            return Float(body * 0.4)
        }
        schedule(buffer)
    }

    private func playNoiseBurst() {
        let sampleRate: Double = 44_100
        let duration: Double = 0.10
        var lastSample: Double = 0
        let buffer = makeBuffer(duration: duration, sampleRate: sampleRate) { t, _ in
            let env = max(0, 1 - (t / duration))
            let white = Double.random(in: -1...1)
            // low-pass via simple IIR so it sounds less hissy
            lastSample = lastSample * 0.6 + white * 0.4
            return Float(lastSample * env * 0.25)
        }
        schedule(buffer)
    }

    private func makeBuffer(
        duration: Double,
        sampleRate: Double,
        fill: (Double, Int) -> Float
    ) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        guard frameCount > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return nil }
        buffer.frameLength = frameCount
        guard let leftPointer = buffer.floatChannelData?[0],
              let rightPointer = buffer.floatChannelData?[1] else { return nil }
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let s = fill(t, i)
            leftPointer[i] = s
            rightPointer[i] = s
        }
        return buffer
    }

    private func schedule(_ buffer: AVAudioPCMBuffer?) {
        guard let buffer = buffer else { return }
        startIfNeeded()
        guard running else { return }
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: mixer, format: buffer.format)
        player.scheduleBuffer(buffer, at: nil, options: []) { [weak self] in
            DispatchQueue.main.async {
                self?.engine.detach(player)
            }
        }
        player.play()
    }
}

enum Haptics {
    static func make() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()
        gen.impactOccurred()
    }
    static func miss() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.prepare()
        gen.impactOccurred()
    }
}
