// Quita el viento de un clip · Purah
// Uso: ./sin_viento <clip.mov> <salida.m4a> <vozDesde> <vozHasta> [corteHz]
// Silencia todo fuera del tramo con voz (fundidos de 60 ms) y, dentro, aplica un filtro paso alto
// (dos biquads de 2.º orden, 24 dB/oct; por defecto 180 Hz) que se lleva el retumbe grave del aire.
// La salida dura lo mismo que el clip, así que los tiempos del plan no cambian.
import AVFoundation
let a = CommandLine.arguments
let desde = Double(a[3])!, hasta = Double(a[4])!, fc = a.count > 5 ? Double(a[5])! : 180
let asset = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let rd = try! AVAssetReader(asset: asset)
let sr = 48000.0
let o = AVAssetReaderTrackOutput(track: asset.tracks(withMediaType: .audio)[0], outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true, AVLinearPCMIsNonInterleaved: false, AVNumberOfChannelsKey: 2, AVSampleRateKey: sr])
rd.add(o); rd.startReading()
var s = [Float]()
while let sb = o.copyNextSampleBuffer() {
  let bb = CMSampleBufferGetDataBuffer(sb)!; var len = 0; var p: UnsafeMutablePointer<Int8>?
  CMBlockBufferGetDataPointer(bb, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &len, dataPointerOut: &p)
  p!.withMemoryRebound(to: Float.self, capacity: len / 4) { s.append(contentsOf: UnsafeBufferPointer(start: $0, count: len / 4)) }
}
// paso alto Butterworth (RBJ), dos etapas por canal
let w0 = 2 * Double.pi * fc / sr, q = 0.7071, al = sin(w0) / (2 * q), c = cos(w0)
let b0 = (1 + c) / 2 / (1 + al), b1 = -(1 + c) / (1 + al), b2 = (1 + c) / 2 / (1 + al), a1 = -2 * c / (1 + al), a2 = (1 - al) / (1 + al)
for ch in 0..<2 { for _ in 0..<2 {
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0
  var i = ch
  while i < s.count { let x = Double(s[i]); let y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; s[i] = Float(y); i += 2 }
} }
// silencio fuera de la voz, con fundidos
let f = 0.06
for k in 0..<(s.count / 2) {
  let t = Double(k) / sr
  let g = t < desde - f || t > hasta + f ? 0.0 : (t < desde ? (t - (desde - f)) / f : (t > hasta ? 1 - (t - hasta) / f : 1.0))
  s[2 * k] *= Float(g); s[2 * k + 1] *= Float(g)
}
let fmt = AVAudioFormat(standardFormatWithSampleRate: sr, channels: 2)!
let out = URL(fileURLWithPath: a[2]); try? FileManager.default.removeItem(at: out)
func escribir() {  // en una función: el archivo se cierra al salir (si no, el .m4a queda vacío)
let file = try! AVAudioFile(forWriting: out, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: sr, AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 256000])
let n = s.count / 2; let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(n))!; buf.frameLength = AVAudioFrameCount(n)
for k in 0..<n { buf.floatChannelData![0][k] = s[2 * k]; buf.floatChannelData![1][k] = s[2 * k + 1] }
try! file.write(from: buf)
}
escribir()
print("OK \(String(format: "%.2f", Double(s.count / 2) / sr)) s · voz \(desde)–\(hasta) s · paso alto \(Int(fc)) Hz")
