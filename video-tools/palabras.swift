// palabras <trabajos.json> <salida.json> · Purah
// Transcribe cada tramo con el reconocimiento de voz de Apple (en el dispositivo, es-ES) y guarda cada palabra con su tiempo.
import Foundation
import Speech
import AVFoundation
let a = CommandLine.arguments
struct Job: Decodable { let file: String; let tin: Double; let tout: Double }
let jobs = try! JSONDecoder().decode([Job].self, from: Data(contentsOf: URL(fileURLWithPath: a[1])))
let salida = URL(fileURLWithPath: a[2])
var resultados: [[String: Any]] = []
func fin(_ extra: [String: Any] = [:]) -> Never {
  var o: [String: Any] = ["clips": resultados]; o.merge(extra) { $1 }
  try! JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted]).write(to: salida); exit(0)
}
func recorte(_ j: Job) -> URL {
  let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("palabras_\(getpid())_\(resultados.count).m4a"); try? FileManager.default.removeItem(at: tmp)
  let ex = AVAssetExportSession(asset: AVURLAsset(url: URL(fileURLWithPath: j.file)), presetName: AVAssetExportPresetAppleM4A)!
  ex.outputURL = tmp; ex.outputFileType = .m4a; ex.timeRange = CMTimeRange(start: CMTime(seconds: j.tin, preferredTimescale: 600), end: CMTime(seconds: j.tout, preferredTimescale: 600))
  let s = DispatchSemaphore(value: 0); ex.exportAsynchronously { s.signal() }; s.wait(); return tmp
}
let rec = SFSpeechRecognizer(locale: Locale(identifier: "es-ES"))!; rec.queue = OperationQueue()
func siguiente(_ i: Int) {
  if i >= jobs.count { fin() }
  let j = jobs[i]; let url = recorte(j)
  let req = SFSpeechURLRecognitionRequest(url: url); req.requiresOnDeviceRecognition = true; req.shouldReportPartialResults = false; req.addsPunctuation = true
  rec.recognitionTask(with: req) { r, e in
    if let e = e { resultados.append(["file": j.file, "error": e.localizedDescription]); siguiente(i + 1); return }
    guard let r = r, r.isFinal else { return }
    let w = r.bestTranscription.segments.map { ["w": $0.substring, "t": $0.timestamp + j.tin, "d": $0.duration, "c": Double($0.confidence)] as [String: Any] }
    resultados.append(["file": j.file, "tin": j.tin, "tout": j.tout, "texto": r.bestTranscription.formattedString, "palabras": w])
    try? FileManager.default.removeItem(at: url); siguiente(i + 1)
  }
}
SFSpeechRecognizer.requestAuthorization { st in
  guard st == .authorized else { fin(["error": "sin permiso de Reconocimiento de voz (\(st.rawValue))"]) }
  siguiente(0)
}
RunLoop.main.run()
