// Cámara lenta con impacto para reels · Link, 29/10/2026
// Uso: ./camara_lenta <clip.mov> <desde> <hasta> <factor> <congelado_s> <salida.mov>
// Toma el tramo [desde, hasta] del clip (ya coloreado), lo ralentiza ×factor fundiendo fotogramas vecinos,
// y al final congela el último fotograma <congelado_s> segundos con un golpe: destello blanco de 2 fotogramas,
// zoom de 1 a 1,10 y sacudida que se apaga en 0,3 s. Misma resolución que el clip, 30 fps, sin audio.
import AVFoundation; import CoreImage
let a = CommandLine.arguments
let src = AVURLAsset(url: URL(fileURLWithPath: a[1])); let t0 = Double(a[2])!, t1 = Double(a[3])!, k = Double(a[4])!, frz = Double(a[5])!
let tr = src.tracks(withMediaType: .video)[0]; let sz = tr.naturalSize.applying(tr.preferredTransform); let W = Int(abs(sz.width)), H = Int(abs(sz.height))
let rd = try! AVAssetReader(asset: src); rd.timeRange = CMTimeRange(start: CMTime(seconds: t0, preferredTimescale: 600), end: CMTime(seconds: t1 + 0.05, preferredTimescale: 600))
let o = AVAssetReaderTrackOutput(track: tr, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]); rd.add(o); rd.startReading()
var fr: [(Double, CIImage)] = []
while let sb = o.copyNextSampleBuffer(), let pb = CMSampleBufferGetImageBuffer(sb) { fr.append((CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sb)), CIImage(cvPixelBuffer: pb).transformed(by: tr.preferredTransform))) }
let ctx = CIContext()
let out = URL(fileURLWithPath: a[6]); try? FileManager.default.removeItem(at: out)
let w = try! AVAssetWriter(outputURL: out, fileType: .mov)
let inp = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H, AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 60_000_000]])
let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H])
w.add(inp); w.startWriting(); w.startSession(atSourceTime: .zero)
let ext = CGRect(x: 0, y: 0, width: W, height: H)
func norm(_ im: CIImage) -> CIImage { im.transformed(by: CGAffineTransform(translationX: -im.extent.minX, y: -im.extent.minY)) }
func frameAt(_ t: Double) -> CIImage {  // fundido entre los dos fotogramas vecinos
  guard let j = fr.lastIndex(where: { $0.0 <= t }) else { return norm(fr[0].1) }
  if j + 1 >= fr.count { return norm(fr[j].1) }
  let (ta, ia) = fr[j], (tb, ib) = fr[j + 1]; let m = CGFloat((t - ta) / (tb - ta))
  let top = norm(ib).applyingFilter("CIColorMatrix", parameters: ["inputAVector": CIVector(x: 0, y: 0, z: 0, w: m)])
  return top.composited(over: norm(ia))
}
var n = 0
func put(_ im: CIImage) {
  var pb: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &pb); ctx.render(im.cropped(to: ext), to: pb!)
  while !inp.isReadyForMoreMediaData { usleep(2000) }
  ad.append(pb!, withPresentationTime: CMTime(value: CMTimeValue(n), timescale: 30)); n += 1
}
let nSlow = Int(((t1 - t0) * k * 30).rounded())
for i in 0..<nSlow { put(frameAt(t0 + Double(i) / 30 / k)) }
let last = frameAt(t1); let nF = Int((frz * 30).rounded())
for i in 0..<nF {
  let e = Double(i) / 30; let z = 1 + 0.06 * min(1, e / 0.12); let sh = max(0, 1 - e / 0.3) * 28
  let dx = sh * sin(e * 90), dy = sh * cos(e * 70)
  var im = last.transformed(by: CGAffineTransform(translationX: -CGFloat(W) / 2, y: -CGFloat(H) / 2).concatenating(CGAffineTransform(scaleX: CGFloat(z), y: CGFloat(z))).concatenating(CGAffineTransform(translationX: CGFloat(W) / 2 + CGFloat(dx), y: CGFloat(H) / 2 + CGFloat(dy))))
  if i < 2 { im = CIImage(color: CIColor(red: 1, green: 1, blue: 1, alpha: i == 0 ? 0.85 : 0.4)).cropped(to: ext).composited(over: im) }
  put(im)
}
inp.markAsFinished(); let s = DispatchSemaphore(value: 0); w.finishWriting { s.signal() }; s.wait()
print("OK", n, "fotogramas", String(format: "%.2f s", Double(n) / 30))
