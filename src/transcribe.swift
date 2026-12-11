// Transcribes an audio file on-device with SpeechAnalyzer (macOS 26). Usage: transcribe <file.wav>
import Foundation
import Speech
import AVFoundation

@main
struct Transcribe {
  static func main() async {
    let args = CommandLine.arguments
    guard args.count > 1 else { print("usage: transcribe <file>"); exit(2) }
    do {
      let locale = Locale(identifier: "en-US")
      let transcriber = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
      // the model download fails with "not subscribed" unless the locale is reserved first
      guard SpeechTranscriber.isAvailable else {
        print("ERROR: on-device transcription isn't available on this Mac")
        exit(1)
      }
      let reserved = try await AssetInventory.reserve(locale: locale)
      if !reserved { FileHandle.standardError.write("couldn't reserve \(locale.identifier) (reserved: \(await AssetInventory.reservedLocales))\n".data(using: .utf8)!) }
      if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
        FileHandle.standardError.write("installing speech assets...\n".data(using: .utf8)!)
        try await request.downloadAndInstall()
      }
      let analyzer = SpeechAnalyzer(modules: [transcriber])
      let file = try AVAudioFile(forReading: URL(fileURLWithPath: args[1]))
      let collector = Task { () -> String in
        var text = ""
        for try await result in transcriber.results { text += String(result.text.characters) }
        return text
      }
      if let last = try await analyzer.analyzeSequence(from: file) {
        try await analyzer.finalizeAndFinish(through: last)
      } else {
        await analyzer.cancelAndFinishNow()
      }
      let text = try await collector.value.trimmingCharacters(in: .whitespacesAndNewlines)
      print(text.isEmpty ? "(no speech)" : text)
    } catch {
      print("ERROR: \(error)")
      exit(1)
    }
  }
}
