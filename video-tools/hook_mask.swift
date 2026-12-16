// Gancho «pasa por debajo» · Purah
// Uso: ./hook_mask <clip.mov> <tin> <tout> <cambio> <titulo.png> <salida.mov>
// Antes de <cambio> (tiempo del clip) el título va DELANTE de la persona; después, la persona
// recortada (Vision) queda DELANTE del título, así parece que pasa por debajo.
// La silueta se suaviza en el tiempo (mediana de 3 fotogramas) para que no haya manchas de un fotograma.
// Opcional (tras el color): <bajaDesde> <bajaHasta> <dy> → el título empieza dy px más arriba y baja a su sitio entre esos tiempos del clip.
import AVFoundation
import CoreImage
import Vision
import AppKit

let a = CommandLine.arguments
let src = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let tin = Double(a[2])!, tout = Double(a[3])!, cambio = Double(a[4])!
let titulo = CIImage(contentsOf: URL(fileURLWithPath: a[5]))!
let outURL = URL(fileURLWithPath: a[6]); try? FileManager.default.removeItem(at: outURL)
let W = 1080.0, H = 1920.0
let ctx = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])
// color opcional: <lut.rgba> <wbR> <wbB>
var cube: CIFilter? = nil; var wbR: CGFloat = 1, wbB: CGFloat = 1
if a.count > 9 { let c = CIFilter(name: "CIColorCubeWithColorSpace")!; c.setValue(33, forKey: "inputCubeDimension"); c.setValue(try! Data(contentsOf: URL(fileURLWithPath: a[7])), forKey: "inputCubeData"); c.setValue(CGColorSpace(name: CGColorSpace.sRGB)!, forKey: "inputColorSpace"); cube = c; wbR = CGFloat(Double(a[8])!); wbB = CGFloat(Double(a[9])!) }
let ruido = CIFilter(name: "CIRandomGenerator")!.outputImage!
let vt = src.tracks(withMediaType: .video)[0]
let tr = vt.preferredTransform
func lector() -> AVAssetReaderTrackOutput {
  let r = try! AVAssetReader(asset: src)
  r.timeRange = CMTimeRange(start: CMTime(seconds: tin, preferredTimescale: 600), end: CMTime(seconds: tout, preferredTimescale: 600))
  let o = AVAssetReaderTrackOutput(track: vt, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]); r.add(o); r.startReading()
  lectores.append(r); return o
}
var lectores: [AVAssetReader] = []
// fotograma enderezado, a 1080×1920 y con el color aplicado
func preparar(_ pb: CVPixelBuffer, _ n: Int) -> CIImage {
  var img = CIImage(cvPixelBuffer: pb)
  if tr.b == 1 && tr.c == -1 { img = img.oriented(.right) } else if tr.b == -1 && tr.c == 1 { img = img.oriented(.left) } else if tr.a == -1 { img = img.oriented(.down) }
  img = img.transformed(by: CGAffineTransform(translationX: -img.extent.minX, y: -img.extent.minY))
  let k = max(W / img.extent.width, H / img.extent.height)
  img = img.transformed(by: CGAffineTransform(scaleX: k, y: k)).cropped(to: CGRect(x: 0, y: 0, width: W, height: H))
  if let c = cube {
    img = img.applyingFilter("CIColorMatrix", parameters: ["inputRVector": CIVector(x: wbR, y: 0, z: 0, w: 0), "inputBVector": CIVector(x: 0, y: 0, z: wbB, w: 0)])
    c.setValue(img, forKey: kCIInputImageKey); img = c.outputImage!.applyingFilter("CIVignette", parameters: [kCIInputIntensityKey: 0.35, kCIInputRadiusKey: 1.6])
    let g = ruido.transformed(by: CGAffineTransform(translationX: CGFloat(n * 37 % 512), y: CGFloat(n * 91 % 512))).cropped(to: img.extent)
      .applyingFilter("CIColorMatrix", parameters: ["inputRVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputGVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputBVector": CIVector(x: 0.025, y: 0, z: 0, w: 0), "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1), "inputBiasVector": CIVector(x: -0.0125, y: -0.0125, z: -0.0125, w: 0)])
    img = g.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: img]).cropped(to: CGRect(x: 0, y: 0, width: W, height: H))
  }
  return img
}
// 1.ª pasada: silueta de la persona (Vision) en cada fotograma a partir de <cambio>
let seg = VNGeneratePersonSegmentationRequest(); seg.qualityLevel = .accurate; seg.outputPixelFormat = kCVPixelFormatType_OneComponent8
var siluetas: [Int: CIImage] = [:]
do { let o = lector(); var n = 0
  while let sb = o.copyNextSampleBuffer() {
    guard let pb = CMSampleBufferGetImageBuffer(sb) else { continue }
    if CMSampleBufferGetPresentationTimeStamp(sb).seconds >= cambio {
      let img = preparar(pb, n); try? VNImageRequestHandler(ciImage: img, options: [:]).perform([seg])
      if let m = seg.results?.first?.pixelBuffer { let mi = CIImage(cvPixelBuffer: m); if let cg = ctx.createCGImage(mi, from: mi.extent) { siluetas[n] = CIImage(cgImage: cg) } }
    }
    n += 1 } }
// mediana de 3 fotogramas: quita manchas de un solo fotograma sin frenar el movimiento real
func mediana(_ k: Int) -> CIImage? {
  guard let b = siluetas[k] else { return nil }; let a_ = siluetas[k - 1] ?? b, c = siluetas[k + 1] ?? b
  func mn(_ x: CIImage, _ y: CIImage) -> CIImage { x.applyingFilter("CIDarkenBlendMode", parameters: [kCIInputBackgroundImageKey: y]) }
  func mx(_ x: CIImage, _ y: CIImage) -> CIImage { x.applyingFilter("CILightenBlendMode", parameters: [kCIInputBackgroundImageKey: y]) }
  return mx(mn(a_, b), mn(mx(a_, b), c))
}
let refinar = CIColorKernel(source: """
kernel vec4 refinar(__sample s, __sample m, __sample c) {
  float l = dot(s.rgb, vec3(0.2126, 0.7152, 0.0722));
  float palido = smoothstep(0.48, 0.60, l) * smoothstep(-0.02, 0.06, s.b - s.r);  // claro y frío = coche/cielo; la piel es cálida
  float v = max(c.r, m.r * (1.0 - palido));
  return vec4(v, v, v, 1.0);
}
""")!
// 2.ª pasada: composición
let writer = try! AVAssetWriter(outputURL: outURL, fileType: .mov)
let input = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 40_000_000]])
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H])
writer.add(input); writer.startWriting(); writer.startSession(atSourceTime: .zero)
let out = lector()
var n = 0
while let sb = out.copyNextSampleBuffer() {
  guard let pb = CMSampleBufferGetImageBuffer(sb) else { continue }
  let pts = CMSampleBufferGetPresentationTimeStamp(sb).seconds
  let img = preparar(pb, n)
  let rel = pts - tin; let alpha = max(0, min(1, (rel - 0.2) / 0.25))
  var tit = titulo.applyingFilter("CIColorMatrix", parameters: ["inputAVector": CIVector(x: 0, y: 0, z: 0, w: CGFloat(alpha))])
  if a.count > 12 {  // bajada con un pequeño rebote (ease-out-back)
    let t0 = Double(a[10])!, t1 = Double(a[11])!, dy = Double(a[12])!; let u = max(0, min(1, (pts - t0) / (t1 - t0))), c = 1.4
    let e = 1 + (c + 1) * pow(u - 1, 3) + c * pow(u - 1, 2)
    tit = tit.transformed(by: CGAffineTransform(translationX: 0, y: CGFloat(dy * (1 - e))))
  }
  let conTitulo = tit.composited(over: img)
  var frame = conTitulo
  if let m = mediana(n) {
    // recorte ceñido: erosiona el borde (quita el halo de fondo entre el pelo), suaviza y endurece la transición
    let mask = m.transformed(by: CGAffineTransform(scaleX: W / m.extent.width, y: H / m.extent.height))
      .clampedToExtent().applyingFilter("CIMorphologyMinimum", parameters: [kCIInputRadiusKey: 3]).applyingGaussianBlur(sigma: 2.0)
      .applyingFilter("CIColorMatrix", parameters: ["inputRVector": CIVector(x: 1.8, y: 0, z: 0, w: 0), "inputGVector": CIVector(x: 0, y: 1.8, z: 0, w: 0), "inputBVector": CIVector(x: 0, y: 0, z: 1.8, w: 0), "inputBiasVector": CIVector(x: -0.5, y: -0.5, z: -0.5, w: 0)])
      .applyingFilter("CIColorClamp").cropped(to: img.extent)
    // borde: quita del recorte lo que sea claro y frío (coche/cielo visto entre mechones); el centro de la silueta no se toca
    let nucleo = mask.clampedToExtent().applyingFilter("CIMorphologyMinimum", parameters: [kCIInputRadiusKey: 14]).cropped(to: img.extent)
    let fino = refinar.apply(extent: img.extent, arguments: [img, mask, nucleo])!
    frame = img.applyingFilter("CIBlendWithMask", parameters: [kCIInputBackgroundImageKey: conTitulo, kCIInputMaskImageKey: fino])
  }
  while !input.isReadyForMoreMediaData { usleep(2000) }
  var outPB: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &outPB)
  ctx.render(frame, to: outPB!)
  adaptor.append(outPB!, withPresentationTime: CMTime(seconds: pts - tin, preferredTimescale: 600)); n += 1
}
input.markAsFinished()
let sem = DispatchSemaphore(value: 0); writer.finishWriting { sem.signal() }; sem.wait()
print(writer.status == .completed ? "OK \(n) frames" : "ERROR \(String(describing: writer.error))")
