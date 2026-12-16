// recortar <entrada> <salida> <desde> <hasta> · Purah · recorta un vídeo sin recomprimir (passthrough)
import AVFoundation
let a = CommandLine.arguments
let src = AVURLAsset(url: URL(fileURLWithPath: a[1])); let out = URL(fileURLWithPath: a[2]); try? FileManager.default.removeItem(at: out)
let ex = AVAssetExportSession(asset: src, presetName: AVAssetExportPresetPassthrough)!
ex.outputURL = out; ex.outputFileType = a[2].hasSuffix(".mp4") ? .mp4 : .mov
ex.timeRange = CMTimeRange(start: CMTime(seconds: Double(a[3])!, preferredTimescale: 600), end: CMTime(seconds: Double(a[4])!, preferredTimescale: 600))
let s = DispatchSemaphore(value: 0); ex.exportAsynchronously { s.signal() }; s.wait()
print(ex.status == .completed ? "OK" : "ERROR \(String(describing: ex.error))")
