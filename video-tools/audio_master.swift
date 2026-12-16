// Masterización de audio para reels · Purah
// Uso: ./audio_master <entrada.mp4> <salida.mp4> [LUFS objetivo, por defecto -14]
// Toma el audio del vídeo y lo procesa: filtro de graves (80 Hz), presencia (+2,5 dB a 4 kHz),
// compresión suave, normalización a -14 LUFS (medición ITU-R BS.1770, con puerta) y limitador a -1 dBTP.
// Después vuelve a juntar el audio con el vídeo sin recomprimir la imagen.
// Opcional <fx.m4a>: música + efectos que se suman DESPUÉS de procesar la voz (con la misma ganancia, sin compresión),
// para que los efectos no queden aplastados por el compresor de la voz.
import AVFoundation
import Accelerate

let args = CommandLine.arguments
let inURL = URL(fileURLWithPath: args[1]), outURL = URL(fileURLWithPath: args[2])
let target = args.count > 3 ? Double(args[3])! : -14.0
let asset = AVURLAsset(url: inURL)
let SR = 48000.0

// 1) Leer el audio a PCM float estéreo
let reader = try! AVAssetReader(asset: asset)
let aout = AVAssetReaderTrackOutput(track: asset.tracks(withMediaType: .audio)[0], outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true, AVLinearPCMIsNonInterleaved: false, AVNumberOfChannelsKey: 2, AVSampleRateKey: SR])
reader.add(aout); reader.startReading()
var inter = [Float]()
while let sb = aout.copyNextSampleBuffer() { let bb = CMSampleBufferGetDataBuffer(sb)!; var len = 0; var p: UnsafeMutablePointer<Int8>?; CMBlockBufferGetDataPointer(bb, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &len, dataPointerOut: &p); p!.withMemoryRebound(to: Float.self, capacity: len / 4) { inter.append(contentsOf: UnsafeBufferPointer(start: $0, count: len / 4)) } }
var n = inter.count / 2
var L = [Float](repeating: 0, count: n), R = [Float](repeating: 0, count: n)
for i in 0..<n { L[i] = inter[2 * i]; R[i] = inter[2 * i + 1] }

// 2) Biquads (RBJ)
struct Biquad { var b0, b1, b2, a1, a2: Double; var z1 = 0.0, z2 = 0.0
  mutating func run(_ x: inout [Float]) { for i in 0..<x.count { let v = Double(x[i]); let y = b0 * v + z1; z1 = b1 * v - a1 * y + z2; z2 = b2 * v - a2 * y; x[i] = Float(y) } } }
func highpass(_ f: Double, q: Double = 0.707) -> Biquad { let w = 2 * .pi * f / SR, al = sin(w) / (2 * q), c = cos(w), a0 = 1 + al
  return Biquad(b0: (1 + c) / 2 / a0, b1: -(1 + c) / a0, b2: (1 + c) / 2 / a0, a1: -2 * c / a0, a2: (1 - al) / a0) }
func peak(_ f: Double, _ db: Double, q: Double = 1.0) -> Biquad { let A = pow(10, db / 40), w = 2 * .pi * f / SR, al = sin(w) / (2 * q), c = cos(w), a0 = 1 + al / A
  return Biquad(b0: (1 + al * A) / a0, b1: -2 * c / a0, b2: (1 - al * A) / a0, a1: -2 * c / a0, a2: (1 - al / A) / a0) }
func shelf(_ f: Double, _ db: Double) -> Biquad { let A = pow(10, db / 40), w = 2 * .pi * f / SR, c = cos(w), s = sin(w), al = s / 2 * sqrt(2.0), sq = 2 * sqrt(A) * al, a0 = (A + 1) - (A - 1) * c + sq
  return Biquad(b0: A * ((A + 1) + (A - 1) * c + sq) / a0, b1: -2 * A * ((A - 1) + (A + 1) * c) / a0, b2: A * ((A + 1) + (A - 1) * c - sq) / a0, a1: 2 * ((A - 1) - (A + 1) * c) / a0, a2: ((A + 1) - (A - 1) * c - sq) / a0) }

for ch in 0..<2 { var x = ch == 0 ? L : R
  var hp1 = highpass(80), hp2 = highpass(80), pr = peak(4000, 2.5, q: 0.9), mud = peak(300, -1.5, q: 1.0)
  hp1.run(&x); hp2.run(&x); mud.run(&x); pr.run(&x)
  if ch == 0 { L = x } else { R = x } }

// 3) Compresor suave (ratio 3:1, umbral -20 dBFS, ataque 8 ms, relevo 120 ms), enlazado estéreo
do { let thr = -20.0, ratio = 3.0, att = exp(-1 / (0.008 * SR)), rel = exp(-1 / (0.12 * SR)); var env = 0.0
  for i in 0..<n { let lvl = Double(max(abs(L[i]), abs(R[i]))); env = lvl > env ? att * env + (1 - att) * lvl : rel * env + (1 - rel) * lvl
    let db = 20 * log10(max(env, 1e-9)); let gr = db > thr ? (thr + (db - thr) / ratio) - db : 0; let g = Float(pow(10, gr / 20)); L[i] *= g; R[i] *= g } }

// 4) Sonoridad integrada (BS.1770: ponderación K, bloques 400 ms con 75 % de solape, puertas -70 LUFS y relativa -10 LU)
func lufs(_ l: [Float], _ r: [Float]) -> Double {
  var kl = l, kr = r; for ch in 0..<2 { var s1 = shelf(1681.97, 4.0), h = highpass(38.13, q: 0.5); if ch == 0 { s1.run(&kl); h.run(&kl) } else { s1.run(&kr); h.run(&kr) } }
  let blk = Int(0.4 * SR), hop = Int(0.1 * SR); var ms = [Double]()
  var i = 0; while i + blk <= kl.count { var s = 0.0; for j in i..<i + blk { s += Double(kl[j] * kl[j] + kr[j] * kr[j]) }; ms.append(s / Double(blk)); i += hop }
  let ld = { (m: Double) in -0.691 + 10 * log10(max(m, 1e-12)) }
  let abs = ms.filter { ld($0) > -70 }; guard !abs.isEmpty else { return -70 }
  let rel = ld(abs.reduce(0, +) / Double(abs.count)) - 10
  let g = abs.filter { ld($0) > rel }; return ld(g.reduce(0, +) / Double(max(1, g.count)))
}
let antes = lufs(L, R)
let gain = Float(pow(10, (target - antes) / 20))
for i in 0..<n { L[i] *= gain; R[i] *= gain }
if args.count > 4 {  // suma música + efectos con la misma ganancia que la voz y vuelve a ajustar el total a la sonoridad objetivo
  let fa = AVURLAsset(url: URL(fileURLWithPath: args[4])); let fr = try! AVAssetReader(asset: fa)
  let fo = AVAssetReaderTrackOutput(track: fa.tracks(withMediaType: .audio)[0], outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true, AVLinearPCMIsNonInterleaved: false, AVNumberOfChannelsKey: 2, AVSampleRateKey: SR])
  fr.add(fo); fr.startReading(); var fx = [Float]()
  while let sb = fo.copyNextSampleBuffer() { let bb = CMSampleBufferGetDataBuffer(sb)!; var len = 0; var p: UnsafeMutablePointer<Int8>?; CMBlockBufferGetDataPointer(bb, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &len, dataPointerOut: &p); p!.withMemoryRebound(to: Float.self, capacity: len / 4) { fx.append(contentsOf: UnsafeBufferPointer(start: $0, count: len / 4)) } }
  let nf = fx.count / 2; if nf > n { L += [Float](repeating: 0, count: nf - n); R += [Float](repeating: 0, count: nf - n); n = nf }  // la música sigue en el cierre (sin voz)
  for i in 0..<nf { L[i] += fx[2 * i] * gain; R[i] += fx[2 * i + 1] * gain }
  let total = lufs(L, R); let g2 = Float(pow(10, (target - total) / 20)); for i in 0..<n { L[i] *= g2; R[i] *= g2 }
}

// 5) Limitador con anticipación (techo -1 dBFS)
do { let ceil: Float = pow(10, -1.0 / 20), look = Int(0.005 * SR), relc = Float(exp(-1 / (0.05 * SR))); var g: Float = 1
  var outL = L, outR = R
  for i in 0..<n { var pk: Float = 0; let e = min(n - 1, i + look); for j in i...e { pk = max(pk, abs(L[j]), abs(R[j])) }
    let need: Float = pk > ceil ? ceil / pk : 1; g = need < g ? need : relc * g + (1 - relc) * need; outL[i] = L[i] * g; outR[i] = R[i] * g }
  L = outL; R = outR }
let despues = lufs(L, R)

// 6) Escribir el audio y juntarlo con el vídeo
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("audio_master_\(getpid()).m4a"); try? FileManager.default.removeItem(at: tmp)
func escribir() {
  let fmt = AVAudioFormat(standardFormatWithSampleRate: SR, channels: 2)!
  let file = try! AVAudioFile(forWriting: tmp, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: SR, AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 256_000])
  let chunk = 48000; var pos = 0
  while pos < n { let c = min(chunk, n - pos); let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(c))!; buf.frameLength = AVAudioFrameCount(c)
    for i in 0..<c { buf.floatChannelData![0][i] = L[pos + i]; buf.floatChannelData![1][i] = R[pos + i] }; try! file.write(from: buf); pos += c }
}
escribir()
let comp = AVMutableComposition()
let v = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
let au = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
let vsrc = asset.tracks(withMediaType: .video)[0]
try! v.insertTimeRange(CMTimeRange(start: .zero, duration: asset.duration), of: vsrc, at: .zero); v.preferredTransform = vsrc.preferredTransform
let aa = AVURLAsset(url: tmp); try! au.insertTimeRange(CMTimeRange(start: .zero, duration: min(aa.duration, asset.duration)), of: aa.tracks(withMediaType: .audio)[0], at: .zero)
try? FileManager.default.removeItem(at: outURL)
let ex = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough)!
ex.outputURL = outURL; ex.outputFileType = .mp4
let sem = DispatchSemaphore(value: 0); ex.exportAsynchronously { sem.signal() }; sem.wait()
try? FileManager.default.removeItem(at: tmp)
print(ex.status == .completed ? String(format: "OK audio %.1f LUFS → %.1f LUFS", antes, despues) : "ERROR \(String(describing: ex.error))")
