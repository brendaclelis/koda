//
//  PCM16WaveFile.swift
//  leanring-buddy
//
//  Minimal WAV container builder for mono PCM16 audio returned by local TTS
//  services.
//

import Foundation

enum PCM16WaveFile {
    static func makeWAVData(pcm16LittleEndian: Data, sampleRate: Int) -> Data {
        let channelCount: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = UInt32(sampleRate) * UInt32(channelCount) * UInt32(bitsPerSample / 8)
        let blockAlign = channelCount * (bitsPerSample / 8)

        var data = Data()
        appendASCII("RIFF", to: &data)
        appendUInt32LE(UInt32(36 + pcm16LittleEndian.count), to: &data)
        appendASCII("WAVE", to: &data)
        appendASCII("fmt ", to: &data)
        appendUInt32LE(16, to: &data)
        appendUInt16LE(1, to: &data)
        appendUInt16LE(channelCount, to: &data)
        appendUInt32LE(UInt32(sampleRate), to: &data)
        appendUInt32LE(byteRate, to: &data)
        appendUInt16LE(blockAlign, to: &data)
        appendUInt16LE(bitsPerSample, to: &data)
        appendASCII("data", to: &data)
        appendUInt32LE(UInt32(pcm16LittleEndian.count), to: &data)
        data.append(pcm16LittleEndian)
        return data
    }

    private static func appendASCII(_ value: String, to data: inout Data) {
        data.append(value.data(using: .ascii) ?? Data())
    }

    private static func appendUInt16LE(_ value: UInt16, to data: inout Data) {
        var littleEndianValue = value.littleEndian
        withUnsafeBytes(of: &littleEndianValue) { data.append(contentsOf: $0) }
    }

    private static func appendUInt32LE(_ value: UInt32, to data: inout Data) {
        var littleEndianValue = value.littleEndian
        withUnsafeBytes(of: &littleEndianValue) { data.append(contentsOf: $0) }
    }
}
