//
//  AudioPlayer.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-18.
//

import AVFoundation

class AudioPlayerStream {
    let engine = AVAudioEngine()
    let playerNode = AVAudioPlayerNode()
    let sampleRate: Double = 44100
    let channels: AVAudioChannelCount = 1

    // Accumulator for incomplete PCM data.
    private var pendingData = Data()
    
    // Minimum bytes required before scheduling a buffer.
    private let bufferThreshold = 4096

    init() {
        engine.attach(playerNode)
        // Use a Float32 format (non-interleaved) for playback.
        guard let floatFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                              sampleRate: sampleRate,
                                              channels: channels,
                                              interleaved: false) else {
            fatalError("Unable to create float audio format")
        }
        engine.connect(playerNode, to: engine.mainMixerNode, format: floatFormat)
        do {
            try engine.start()
            print("Audio engine started")
        } catch {
            print("Error starting audio engine: \(error)")
        }
    }
    
    /// Append incoming data and schedule buffers when enough data is accumulated.
    func streamAudioChunk(_ data: Data) {
        // Append incoming data.
        pendingData.append(data)
        
        let bytesPerFrame = MemoryLayout<Int16>.size
        
        // Process complete buffers while pendingData is large enough.
        while pendingData.count >= bufferThreshold {
            processPendingData(limit: bufferThreshold)
        }
    }
    
    /// Process and schedule up to a given limit of pending data.
    private func processPendingData(limit: Int) {
        let bytesPerFrame = MemoryLayout<Int16>.size
        // Determine how many complete frames we have in the given limit.
        let completeFrameCount = limit / bytesPerFrame
        let validByteCount = completeFrameCount * bytesPerFrame
        
        guard validByteCount > 0 else { return }
        
        // Extract that many bytes.
        let chunkToProcess = pendingData.prefix(validByteCount)
        pendingData.removeFirst(validByteCount)
        
        processAudioChunk(chunkToProcess)
    }
    
    /// Process a complete chunk of Int16 PCM data and schedule it.
    private func processAudioChunk(_ chunk: Data) {
        let bytesPerFrame = MemoryLayout<Int16>.size
        guard chunk.count % bytesPerFrame == 0 else {
            print("Data length is not valid for 16-bit PCM")
            return
        }
        
        let sampleCount = chunk.count / bytesPerFrame
        
        // Create a float format that matches our engine.
        guard let floatFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                              sampleRate: sampleRate,
                                              channels: channels,
                                              interleaved: false),
              let buffer = AVAudioPCMBuffer(pcmFormat: floatFormat, frameCapacity: AVAudioFrameCount(sampleCount)) else {
            print("Failed to create PCM buffer")
            return
        }
        buffer.frameLength = AVAudioFrameCount(sampleCount)
        
        guard let floatChannel = buffer.floatChannelData?[0] else {
            print("Audio buffer has nil floatChannelData")
            return
        }
        
        // Convert each Int16 sample to Float32.
        chunk.withUnsafeBytes { rawBufferPointer in
            guard let int16Pointer = rawBufferPointer.bindMemory(to: Int16.self).baseAddress else {
                print("Failed to bind memory to Int16")
                return
            }
            for i in 0..<sampleCount {
                floatChannel[i] = Float(int16Pointer[i]) / Float(Int16.max)
            }
        }
        
        // Schedule the buffer for playback.
        playerNode.scheduleBuffer(buffer, completionHandler: nil)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }
    
    /// Flush any remaining data when streaming completes.
    func flushPendingData() {
        // If there's any remaining data, ensure it has even length.
        if !pendingData.isEmpty {
            if pendingData.count % MemoryLayout<Int16>.size != 0 {
                // Remove one byte if necessary.
                pendingData.removeLast(1)
            }
            print("Flushing pending data: \(pendingData.count) bytes")
            processAudioChunk(pendingData)
            pendingData.removeAll()
        }
    }
    
    func pause() {
        playerNode.pause()
    }
}
