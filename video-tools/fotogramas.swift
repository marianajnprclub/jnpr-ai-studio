// fotogramas <clip.mov> <salida_prefijo> <t1> [t2 ...] · Purah · guarda JPG de 540 px de ancho, enderezados
import AVFoundation
import AppKit
let a = CommandLine.arguments
let g = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: a[1])))
g.appliesPreferredTrackTransform = true; g.maximumSize = CGSize(width: 540, height: 960)
g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero
for (i, s) in a.dropFirst(3).enumerated() {
  let cg = try! g.copyCGImage(at: CMTime(seconds: Double(s)!, preferredTimescale: 600), actualTime: nil)
  let rep = NSBitmapImageRep(cgImage: cg)
  try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.8])!.write(to: URL(fileURLWithPath: "\(a[2])_\(i).jpg"))
}
