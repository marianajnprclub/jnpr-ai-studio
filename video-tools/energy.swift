import AVFoundation
let a = AVURLAsset(url: URL(fileURLWithPath: CommandLine.arguments[1]))
let t0 = Double(CommandLine.arguments[2])!, t1 = Double(CommandLine.arguments[3])!
let tr = a.tracks(withMediaType: .audio)[0]
let r = try! AVAssetReader(asset: a)
let o = AVAssetReaderTrackOutput(track: tr, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false, AVNumberOfChannelsKey: 1, AVSampleRateKey: 16000])
r.add(o); r.timeRange = CMTimeRange(start: CMTime(seconds: t0, preferredTimescale: 600), end: CMTime(seconds: t1, preferredTimescale: 600)); r.startReading()
var samples = [Int16]()
while let sb = o.copyNextSampleBuffer() { let bb = CMSampleBufferGetDataBuffer(sb)!; var len = 0; var p: UnsafeMutablePointer<Int8>?; CMBlockBufferGetDataPointer(bb, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &len, dataPointerOut: &p); p!.withMemoryRebound(to: Int16.self, capacity: len/2) { samples.append(contentsOf: UnsafeBufferPointer(start: $0, count: len/2)) } }
let win = 1600 // 100 ms
var line = ""
for i in stride(from: 0, to: samples.count - win, by: win) { var s = 0.0; for j in i..<i+win { let v = Double(samples[j]); s += v*v }; let rms = (s/Double(win)).squareRoot(); line += rms > 1500 ? "█" : (rms > 900 ? "▄" : "·") }
print(line)
