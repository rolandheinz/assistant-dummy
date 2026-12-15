import AVFoundation
import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private let speech = KSpeech()

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // K's voice (lib/voice/tts_channel.dart).
    let channel = FlutterMethodChannel(
      name: "digital_assistant/tts", binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.speech.handle(call, result: result) }

    super.awakeFromNib()
  }
}

/// Text-to-speech with the system voices. "speak" answers when K finished
/// (or was stopped), so the app can wait for it. No plugin, so the macOS
/// build needs no CocoaPods.
final class KSpeech: NSObject, AVSpeechSynthesizerDelegate {
  private let synth = AVSpeechSynthesizer()
  private var current: AVSpeechUtterance?
  private var pending: FlutterResult?

  override init() {
    super.init()
    synth.delegate = self
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "speak":
      guard let args = call.arguments as? [String: Any], let text = args["text"] as? String else {
        result(nil)
        return
      }
      stop()
      let u = AVSpeechUtterance(string: text)
      // 1 = the voice's normal speed.
      u.rate = AVSpeechUtteranceDefaultSpeechRate * Float((args["rate"] as? Double) ?? 1)
      u.pitchMultiplier = Float((args["pitch"] as? Double) ?? 1)
      if let language = args["language"] as? String { u.voice = AVSpeechSynthesisVoice(language: language) }
      current = u
      pending = result
      synth.speak(u)
    case "stop":
      stop()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func stop() {
    if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
    finish()
  }

  private func finish() {
    current = nil
    pending?(nil)
    pending = nil
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) {
    if u === current { finish() }
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel u: AVSpeechUtterance) {
    if u === current { finish() }
  }
}
