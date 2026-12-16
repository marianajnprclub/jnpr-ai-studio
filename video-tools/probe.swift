import AVFoundation
let a = AVURLAsset(url: URL(fileURLWithPath: CommandLine.arguments[1]))
print(String(format: "%.3f", a.duration.seconds))
