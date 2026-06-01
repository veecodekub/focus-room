import AVFoundation
import Foundation

final class AmbientSoundService {
    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var phase: Double = 0
    private var secondPhase: Double = 0
    private var randomSeed: UInt64 = 0x1234ABCD

    func play(_ sound: AmbientSound) {
        stop()
        guard sound != .silence else { return }

        let engine = AVAudioEngine()
        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
        let sourceNode = makeSourceNode(for: sound, sampleRate: format.sampleRate)

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.18

        do {
            try engine.start()
            self.engine = engine
            self.sourceNode = sourceNode
        } catch {
            engine.stop()
        }
    }

    func stop() {
        engine?.stop()
        if let sourceNode {
            engine?.detach(sourceNode)
        }
        sourceNode = nil
        engine = nil
    }

    private func makeSourceNode(for sound: AmbientSound, sampleRate: Double) -> AVAudioSourceNode {
        AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)

            for frame in 0..<Int(frameCount) {
                let sample = self.sample(for: sound, sampleRate: sampleRate)
                for buffer in ablPointer {
                    let data = buffer.mData?.assumingMemoryBound(to: Float.self)
                    data?[frame] = Float(sample)
                }
            }

            return noErr
        }
    }

    private func sample(for sound: AmbientSound, sampleRate: Double) -> Double {
        switch sound {
        case .rain:
            return filteredNoise(amount: 0.55) * 0.7 + sine(phase: &phase, frequency: 80, sampleRate: sampleRate) * 0.08
        case .cafe:
            let murmur = sine(phase: &phase, frequency: 132, sampleRate: sampleRate) * 0.22
            let room = sine(phase: &secondPhase, frequency: 196, sampleRate: sampleRate) * 0.12
            return murmur + room + filteredNoise(amount: 0.12)
        case .night:
            let pad = sine(phase: &phase, frequency: 58, sampleRate: sampleRate) * 0.14
            let shimmer = sine(phase: &secondPhase, frequency: 880, sampleRate: sampleRate) * 0.025
            return pad + shimmer + filteredNoise(amount: 0.04)
        case .silence:
            return 0
        }
    }

    private func sine(phase: inout Double, frequency: Double, sampleRate: Double) -> Double {
        let value = sin(phase)
        phase += 2 * .pi * frequency / sampleRate
        if phase > 2 * .pi {
            phase -= 2 * .pi
        }
        return value
    }

    private func filteredNoise(amount: Double) -> Double {
        randomSeed = randomSeed &* 6_364_136_223_846_793_005 &+ 1
        let raw = Double((randomSeed >> 33) & 0xFFFF) / Double(0xFFFF)
        return (raw * 2 - 1) * amount
    }
}
