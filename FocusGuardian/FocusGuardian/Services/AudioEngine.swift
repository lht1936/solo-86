import Foundation
import AVFoundation

class AudioEngine: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var volume: Float = 0.5
    @Published var noiseType: NoiseType = .white

    private var engine: AVAudioEngine?
    private var noiseNode: AVAudioSourceNode?

    init() {
        setupEngine()
    }

    private func setupEngine() {
        engine = AVAudioEngine()
    }

    func start(noiseType: NoiseType) {
        stop()
        self.noiseType = noiseType

        guard let engine = engine else { return }

        let sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!

        let node = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList in
            guard let self = self else { return noErr }
            let bufferList = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let frameCount = Int(frameCount)

            for frame in 0..<frameCount {
                let sample = self.generateSample()
                for buffer in bufferList {
                    let channelData = buffer.mData!.assumingMemoryBound(to: Float.self)
                    channelData[frame] = sample * self.volume
                }
            }
            return noErr
        }

        noiseNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = volume

        do {
            try engine.start()
            isPlaying = true
        } catch {
            print("AudioEngine start failed: \(error)")
        }
    }

    func stop() {
        if let node = noiseNode, let engine = engine {
            engine.stop()
            engine.disconnectNodeInput(engine.mainMixerNode)
            engine.detach(node)
            noiseNode = nil
        }
        isPlaying = false
    }

    func setVolume(_ newVolume: Float) {
        volume = newVolume
        engine?.mainMixerNode.outputVolume = newVolume
    }

    private var whiteNoiseState: Float = 0
    private var brownNoiseState: Float = 0
    private var pinkNoiseState: (b0: Float, b1: Float, b2: Float, b3: Float, b4: Float, b5: Float, b6: Float) = (0, 0, 0, 0, 0, 0, 0)

    private func generateSample() -> Float {
        switch noiseType {
        case .white:
            return (Float.random(in: -1...1))
        case .brown:
            let white = Float.random(in: -1...1)
            brownNoiseState = (brownNoiseState + (0.02 * white)) / 1.02
            return brownNoiseState * 3.5
        case .pink:
            let white = Float.random(in: -1...1)
            pinkNoiseState.b0 = 0.99886 * pinkNoiseState.b0 + white * 0.0555179
            pinkNoiseState.b1 = 0.99332 * pinkNoiseState.b1 + white * 0.0750759
            pinkNoiseState.b2 = 0.96900 * pinkNoiseState.b2 + white * 0.1538520
            pinkNoiseState.b3 = 0.86650 * pinkNoiseState.b3 + white * 0.3104856
            pinkNoiseState.b4 = 0.55000 * pinkNoiseState.b4 + white * 0.5329522
            pinkNoiseState.b5 = -0.7616 * pinkNoiseState.b5 - white * 0.0168980
            let pink = pinkNoiseState.b0 + pinkNoiseState.b1 + pinkNoiseState.b2 + pinkNoiseState.b3 + pinkNoiseState.b4 + pinkNoiseState.b5 + pinkNoiseState.b6 + white * 0.5362
            pinkNoiseState.b6 = white * 0.115926
            return pink * 0.11
        }
    }
}
