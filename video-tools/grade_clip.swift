// Corrección de color de un clip · Purah
// Uso: ./grade_clip <clip.mov> <tin> <tout> <lut.rgba> <wbR> <wbB> <salida.mov> [colorDesde]
// colorDesde (opcional, segundo del clip original): antes va en blanco y negro; desde ahí, color, con un
// pequeño destello que se apaga en 0,25 s («¿Y si le damos color?»).
// Endereza el clip, aplica balance de blancos, el LUT de 33³, una viñeta muy suave y grano fino.
import AVFoundation
import CoreImage
let a = CommandLine.arguments
let src = AVURLAsset(url: URL(fileURLWithPath: a[1])); let tin = Double(a[2])!, tout = Double(a[3])!
let lut = try! Data(contentsOf: URL(fileURLWithPath: a[4])); let wbR = CGFloat(Double(a[5])!), wbB = CGFloat(Double(a[6])!)
let outURL = URL(fileURLWithPath: a[7]); try? FileManager.default.removeItem(at: outURL)
// colorDesde: «f<N>» = desde el fotograma N contado desde tin (exacto); un número = segundo del clip
let colorFrame: Int? = a.count > 8 && a[8].hasPrefix("f") ? Int(a[8].dropFirst()) : nil
let colorDesde: Double? = a.count > 8 && !a[8].hasPrefix("f") ? Double(a[8]) : nil
let vt = src.tracks(withMediaType: .video)[0]; let tr = vt.preferredTransform
let rd = try! AVAssetReader(asset: src); rd.timeRange = CMTimeRange(start: CMTime(seconds: tin, preferredTimescale: 600), end: CMTime(seconds: tout, preferredTimescale: 600))
let o = AVAssetReaderTrackOutput(track: vt, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]); rd.add(o); rd.startReading()
let disp = vt.naturalSize.applying(tr); let W = abs(disp.width), H = abs(disp.height)
let wr = try! AVAssetWriter(outputURL: outURL, fileType: .mov)
let inp = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H, AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 60_000_000]])
let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H])
wr.add(inp); wr.startWriting(); wr.startSession(atSourceTime: .zero)
let ctx = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])
let cube = CIFilter(name: "CIColorCubeWithColorSpace")!; cube.setValue(33, forKey: "inputCubeDimension"); cube.setValue(lut, forKey: "inputCubeData"); cube.setValue(CGColorSpace(name: CGColorSpace.sRGB)!, forKey: "inputColorSpace")
let ruido = CIFilter(name: "CIRandomGenerator")!.outputImage!
// Ajustes opcionales por variables de entorno (por defecto, el look de siempre):
// BYN_CONTRASTE (1.06) y BYN_EXPO (0 EV) para el blanco y negro · COLOR_SAT (1.0) para el color · DESTELLO (0.9 EV) al entrar el color
// LUZ_FIJA = ruta a un JSON [[pts, ev], ...]: compensa la exposición automática del móvil fotograma a fotograma
let env = ProcessInfo.processInfo.environment
let bynC = Double(env["BYN_CONTRASTE"] ?? "") ?? 1.06, bynE = Double(env["BYN_EXPO"] ?? "") ?? 0, colSat = Double(env["COLOR_SAT"] ?? "") ?? 1.0, destello = Double(env["DESTELLO"] ?? "") ?? 0.9
let luzFija: [[Double]] = env["LUZ_FIJA"].flatMap { try? JSONDecoder().decode([[Double]].self, from: Data(contentsOf: URL(fileURLWithPath: $0))) } ?? []
func evFijo(_ t: Double) -> Double { guard !luzFija.isEmpty else { return 0 }; return luzFija.min(by: { abs($0[0] - t) < abs($1[0] - t) })![1] }
var n = 0
while let sb = o.copyNextSampleBuffer() {
  guard let pb = CMSampleBufferGetImageBuffer(sb) else { continue }
  let pts = CMSampleBufferGetPresentationTimeStamp(sb).seconds
  if pts < tin - 0.0005 { continue }  // el lector a veces entrega un fotograma anterior al corte: con tiempo negativo el escritor falla
  var img = CIImage(cvPixelBuffer: pb)
  if tr.b == 1 && tr.c == -1 { img = img.oriented(.right) } else if tr.b == -1 && tr.c == 1 { img = img.oriented(.left) } else if tr.a == -1 { img = img.oriented(.down) }
  img = img.transformed(by: CGAffineTransform(translationX: -img.extent.minX, y: -img.extent.minY))
  let ext = img.extent
  img = img.applyingFilter("CIColorMatrix", parameters: ["inputRVector": CIVector(x: wbR, y: 0, z: 0, w: 0), "inputBVector": CIVector(x: 0, y: 0, z: wbB, w: 0)])
  cube.setValue(img, forKey: kCIInputImageKey); img = cube.outputImage!
  if colorDesde != nil || colorFrame != nil {
    let u = colorFrame != nil ? Double(n - colorFrame!) / 30.0 : pts - colorDesde!
    if u < 0 { img = img.applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0.0, kCIInputContrastKey: bynC]); if bynE != 0 { img = img.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: bynE]) } }
    else {
      if colSat != 1 { img = img.applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: colSat]) }
      if u < 0.25 && destello > 0 { let k = 1 - u / 0.25; img = img.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: destello * k]) }
    }
  }
  let ev = evFijo(pts); if ev != 0 { img = img.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: ev]) }
  img = img.applyingFilter("CIVignette", parameters: [kCIInputIntensityKey: 0.35, kCIInputRadiusKey: 1.6])
  let g = ruido.transformed(by: CGAffineTransform(translationX: CGFloat(n * 37 % 512), y: CGFloat(n * 91 % 512))).cropped(to: ext)
    .applyingFilter("CIColorMatrix", parameters: ["inputRVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputGVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputBVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1), "inputBiasVector": CIVector(x: -0.0125, y: -0.0125, z: -0.0125, w: 0)])
  img = g.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: img]).cropped(to: ext)
  while !inp.isReadyForMoreMediaData { usleep(2000) }
  var opb: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &opb); ctx.render(img, to: opb!)
  ad.append(opb!, withPresentationTime: CMTime(seconds: pts - tin, preferredTimescale: 600)); n += 1
}
inp.markAsFinished(); let sem = DispatchSemaphore(value: 0); wr.finishWriting { sem.signal() }; sem.wait()
print(wr.status == .completed ? "OK \(n) frames \(Int(W))x\(Int(H))" : "ERROR \(String(describing: wr.error))")
