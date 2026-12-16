// sfx_mezcla <video.mp4> <salida.mp4> <efectos.json> · Purah
// Suma efectos de sonido a un vídeo ya exportado SIN volver a comprimir la imagen.
// efectos.json: [{"file": ruta.wav, "at": segundo del vídeo, "vol": 0–1}, ...]
// Opcional [bajarDesde volumen]: baja el audio original desde ese segundo (rampa de 0,3 s) para que se oigan los efectos.
import AVFoundation
let a = CommandLine.arguments
struct Fx: Decodable { let file: String; let at: Double; let vol: Double }
let fxs = try! JSONDecoder().decode([Fx].self, from: Data(contentsOf: URL(fileURLWithPath: a[3])))
let src = AVURLAsset(url: URL(fileURLWithPath: a[1])); let dur = src.duration
let tmp = URL(fileURLWithPath: NSTemporaryDirectory() + "sfx_mezcla_audio.m4a"); try? FileManager.default.removeItem(at: tmp)
func t(_ s: Double) -> CMTime { CMTime(seconds: s, preferredTimescale: 48000) }
// 1) audio: original + efectos
let comp = AVMutableComposition(); var params = [AVMutableAudioMixInputParameters]()
if let at = src.tracks(withMediaType: .audio).first {
  let tr = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
  try! tr.insertTimeRange(CMTimeRange(start: .zero, duration: dur), of: at, at: .zero)
  if a.count > 5, let desde = Double(a[4]), let vol = Float(a[5]) {
    let p = AVMutableAudioMixInputParameters(track: tr); p.setVolume(1, at: .zero)
    p.setVolumeRamp(fromStartVolume: 1, toEndVolume: vol, timeRange: CMTimeRange(start: t(desde), duration: t(0.3))); params.append(p)
  }
}
for f in fxs {
  let fa = AVURLAsset(url: URL(fileURLWithPath: f.file)); guard let ft = fa.tracks(withMediaType: .audio).first else { continue }
  let start = max(0, f.at); let len = min(CMTimeGetSeconds(fa.duration), CMTimeGetSeconds(dur) - start); if len <= 0 { continue }
  let tr = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
  try! tr.insertTimeRange(CMTimeRange(start: .zero, duration: t(len)), of: ft, at: t(start))
  let p = AVMutableAudioMixInputParameters(track: tr); p.setVolume(Float(f.vol), at: .zero); params.append(p)
}
let mix = AVMutableAudioMix(); mix.inputParameters = params
let ex = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetAppleM4A)!
ex.outputURL = tmp; ex.outputFileType = .m4a; ex.audioMix = mix; ex.timeRange = CMTimeRange(start: .zero, duration: dur)
let s1 = DispatchSemaphore(value: 0); ex.exportAsynchronously { s1.signal() }; s1.wait()
guard ex.status == .completed else { print("ERROR audio", ex.error as Any); exit(1) }
// 2) vídeo sin recomprimir + audio nuevo
let c2 = AVMutableComposition()
let vt = src.tracks(withMediaType: .video)[0]
let v = c2.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
try! v.insertTimeRange(CMTimeRange(start: .zero, duration: dur), of: vt, at: .zero); v.preferredTransform = vt.preferredTransform
let na = AVURLAsset(url: tmp); let au = c2.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
try! au.insertTimeRange(CMTimeRange(start: .zero, duration: min(na.duration, dur)), of: na.tracks(withMediaType: .audio)[0], at: .zero)
let out = URL(fileURLWithPath: a[2]); try? FileManager.default.removeItem(at: out)
let ex2 = AVAssetExportSession(asset: c2, presetName: AVAssetExportPresetPassthrough)!
ex2.outputURL = out; ex2.outputFileType = .mp4
let s2 = DispatchSemaphore(value: 0); ex2.exportAsynchronously { s2.signal() }; s2.wait()
print(ex2.status == .completed ? "OK \(fxs.count) efectos" : "ERROR \(String(describing: ex2.error))")
