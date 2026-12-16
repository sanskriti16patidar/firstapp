//
//  SoundEngine.swift
//  StyleSpinner
//
//  Synthesizes crisp tactile wheel-peg clicks and celebratory chimes in memory
//  using AVAudioPlayer without needing external audio asset files.
//

import AVFoundation
import Foundation

@MainActor
final class SoundEngine {
    static let shared = SoundEngine()

    private var players: [AVAudioPlayer] = []
    private let tickDataLow: Data
    private let tickDataHigh: Data
    private let chimeData: Data

    private init() {
        tickDataLow = Self.makeClickWAV(frequency: 760, duration: 0.018, amplitude: 0.32)
        tickDataHigh = Self.makeClickWAV(frequency: 1120, duration: 0.016, amplitude: 0.38)
        chimeData = Self.makeChordWAV(frequencies: [523.25, 659.25, 783.99, 1046.50], duration: 0.42)

        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func playTick(intensity: Double = 0.7) {
        let data = intensity > 0.65 ? tickDataHigh : tickDataLow
        play(data: data, volume: Float(max(0.18, min(0.75, intensity))))
    }

    func playWinChime() {
        play(data: chimeData, volume: 0.65)
    }

    private func play(data: Data, volume: Float) {
        guard !data.isEmpty else { return }
        do {
            let player = try AVAudioPlayer(data: data)
            player.volume = volume
            player.prepareToPlay()
            player.play()
            players.removeAll { !$0.isPlaying }
            players.append(player)
        } catch {
            // Silently ignore audio playback errors on muted/headless environments.
        }
    }

    // MARK: - In-Memory PCM WAV Synthesis

    private static func makeClickWAV(frequency: Double, duration: Double, amplitude: Double) -> Data {
        let sampleRate = 44_100
        let sampleCount = Int(Double(sampleRate) * duration)
        var samples = [Int16](repeating: 0, count: sampleCount)

        for i in 0..<sampleCount {
            let t = Double(i) / Double(sampleRate)
            let envelope = exp(-t * 180.0)
            let wave = sin(2.0 * .pi * frequency * t) + 0.35 * sin(2.0 * .pi * (frequency * 1.9) * t)
            let scaled = max(-1.0, min(1.0, wave * envelope * amplitude))
            samples[i] = Int16(scaled * Double(Int16.max))
        }

        return encodeWAV(samples: samples, sampleRate: sampleRate)
    }

    private static func makeChordWAV(frequencies: [Double], duration: Double) -> Data {
        let sampleRate = 44_100
        let sampleCount = Int(Double(sampleRate) * duration)
        var samples = [Int16](repeating: 0, count: sampleCount)

        for i in 0..<sampleCount {
            let t = Double(i) / Double(sampleRate)
            var mixed = 0.0
            for (idx, freq) in frequencies.enumerated() {
                let noteStart = Double(idx) * 0.045
                guard t >= noteStart else { continue }
                let localT = t - noteStart
                let attack = min(1.0, localT / 0.012)
                let decay = exp(-localT * 6.5)
                mixed += sin(2.0 * .pi * freq * localT) * attack * decay
            }
            let normalized = max(-1.0, min(1.0, (mixed / Double(max(frequencies.count, 1))) * 0.85))
            samples[i] = Int16(normalized * Double(Int16.max))
        }

        return encodeWAV(samples: samples, sampleRate: sampleRate)
    }

    private static func encodeWAV(samples: [Int16], sampleRate: Int) -> Data {
        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = UInt32(sampleRate) * UInt32(numChannels) * UInt32(bitsPerSample / 8)
        let blockAlign = numChannels * (bitsPerSample / 8)
        let dataSize = UInt32(samples.count * MemoryLayout<Int16>.size)
        let chunkSize = 36 + dataSize

        var data = Data()
        data.append("RIFF".data(using: .ascii)!)
        data.append(littleEndianBytes(chunkSize))
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!)
        data.append(littleEndianBytes(UInt32(16)))
        data.append(littleEndianBytes(UInt16(1)))
        data.append(littleEndianBytes(numChannels))
        data.append(littleEndianBytes(UInt32(sampleRate)))
        data.append(littleEndianBytes(byteRate))
        data.append(littleEndianBytes(blockAlign))
        data.append(littleEndianBytes(bitsPerSample))
        data.append("data".data(using: .ascii)!)
        data.append(littleEndianBytes(dataSize))

        samples.withUnsafeBufferPointer { buffer in
            data.append(UnsafeBufferPointer(
                start: UnsafeRawPointer(buffer.baseAddress)?.assumingMemoryBound(to: UInt8.self),
                count: Int(dataSize)
            ))
        }

        return data
    }

    private static func littleEndianBytes<T: FixedWidthInteger>(_ value: T) -> Data {
        var le = value.littleEndian
        return Data(bytes: &le, count: MemoryLayout<T>.size)
    }
}
