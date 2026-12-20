import Flutter
import UIKit
import Vision

/// On-device text recognition for the scan flows (receipts and shopping
/// lists), exposed to Dart over `dev.hrvojebencik.oboje/text_recognition`
/// (lib/features/scan/data/channel_text_recognizer.dart). The photo never
/// leaves the phone: Apple Vision does the work.
final class TextRecognitionChannel {
  static let name = "dev.hrvojebencik.oboje/text_recognition"

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: name, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      // Receipts send the bare path; lists send {"path", "mode": "list"}.
      var path: String?
      var listMode = false
      if let bare = call.arguments as? String {
        path = bare
      } else if let args = call.arguments as? [String: Any] {
        path = args["path"] as? String
        listMode = (args["mode"] as? String) == "list"
      }
      guard call.method == "recognize", let path else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          let lines = listMode ? try recognizeList(path: path) : try recognize(path: path)
          DispatchQueue.main.async {
            result(lines)
          }
        } catch {
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "recognition_failed",
                message: error.localizedDescription,
                details: nil))
          }
        }
      }
    }
  }

  private static func recognize(path: String) throws -> [[String: Any]] {
    guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
      return []
    }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    if #available(iOS 16.0, *) {
      request.automaticallyDetectsLanguage = true
    }
    let orientation = CGImagePropertyOrientation(image.imageOrientation)
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
    try handler.perform([request])
    return readingOrder(lines(of: request, candidates: 1, pass: 0))
  }

  /// Handwritten shopping lists. Automatic language detection and English
  /// language correction are what broke these: Vision has no Serbian or
  /// Croatian model, so it guessed a language per line and "corrected" the
  /// words towards it. Here the languages are set from the phone's own
  /// (Czech and Polish carry č, ć, š, ž for Serbian and Croatian Latin), and
  /// the photo is read twice, without and with language correction. Every
  /// line comes back with its pass, its confidence and up to three
  /// candidates; Dart (list_recognition.dart) lines the passes up and picks
  /// the reading that is a real grocery word.
  private static func recognizeList(path: String) throws -> [[String: Any]] {
    guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
      return []
    }
    let orientation = CGImagePropertyOrientation(image.imageOrientation)
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])

    let probe = VNRecognizeTextRequest()
    probe.recognitionLevel = .accurate
    let supported = Set((try? probe.supportedRecognitionLanguages()) ?? ["en-US"])
    let latin = listLanguages(cyrillic: false).filter { supported.contains($0) }
    var languageSets: [[String]] = [latin.isEmpty ? ["en-US"] : latin]
    if prefersCyrillic() {
      let cyrillic = listLanguages(cyrillic: true).filter { supported.contains($0) }
      if !cyrillic.isEmpty { languageSets.append(cyrillic) }
    }

    var requests: [VNRecognizeTextRequest] = []
    for languages in languageSets {
      for correction in [false, true] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = languages
        request.usesLanguageCorrection = correction
        if #available(iOS 16.0, *) {
          request.automaticallyDetectsLanguage = false
        }
        // Handwriting on a whole sheet can be small.
        request.minimumTextHeight = 0.012
        requests.append(request)
      }
    }
    try handler.perform(requests)
    var all: [[String: Any]] = []
    for (index, request) in requests.enumerated() {
      all.append(contentsOf: readingOrder(lines(of: request, candidates: 3, pass: index)))
    }
    return all
  }

  /// Vision languages for a shopping list, best first: the phone's own
  /// languages where Vision has them, then English.
  private static func listLanguages(cyrillic: Bool) -> [String] {
    if cyrillic { return ["ru-RU", "uk-UA"] }
    var out: [String] = []
    func add(_ codes: [String]) {
      for code in codes where !out.contains(code) { out.append(code) }
    }
    for preferred in Locale.preferredLanguages {
      let code = preferred.lowercased()
      if code.hasPrefix("sr") || code.hasPrefix("hr") || code.hasPrefix("bs")
        || code.hasPrefix("cnr") || code.hasPrefix("sl")
      {
        add(["cs-CZ", "pl-PL"])
      } else if code.hasPrefix("de") {
        add(["de-DE"])
      } else if code.hasPrefix("es") {
        add(["es-ES"])
      } else if code.hasPrefix("it") {
        add(["it-IT"])
      } else if code.hasPrefix("fr") {
        add(["fr-FR"])
      } else if code.hasPrefix("pt") {
        add(["pt-BR"])
      } else if code.hasPrefix("tr") {
        add(["tr-TR"])
      }
    }
    add(["en-US"])
    return out
  }

  /// Serbian set to Cyrillic (plain "sr" is Cyrillic on iOS).
  private static func prefersCyrillic() -> Bool {
    Locale.preferredLanguages.contains { language in
      let code = language.lowercased()
      return code.hasPrefix("sr") && !code.contains("latn")
    }
  }

  private static func lines(
    of request: VNRecognizeTextRequest, candidates: Int, pass: Int
  ) -> [[String: Any]] {
    let observations = request.results ?? []
    var lines: [[String: Any]] = []
    for observation in observations {
      let top = observation.topCandidates(candidates)
      guard let candidate = top.first else { continue }
      let text = candidate.string.trimmingCharacters(in: .whitespacesAndNewlines)
      if text.isEmpty { continue }
      // Vision boxes are normalised with a bottom-left origin; Dart wants
      // top-left.
      let box = observation.boundingBox
      var line: [String: Any] = [
        "text": text,
        "left": Double(box.minX),
        "top": Double(1.0 - box.maxY),
        "width": Double(box.width),
        "height": Double(box.height),
        "confidence": Double(candidate.confidence),
        "pass": pass,
      ]
      if top.count > 1 {
        line["candidates"] = top.map {
          $0.string.trimmingCharacters(in: .whitespacesAndNewlines)
        }
      }
      lines.append(line)
    }
    return lines
  }

  private static func readingOrder(_ lines: [[String: Any]]) -> [[String: Any]] {
    let sorted = lines.sorted { a, b in
      let cyA = ((a["top"] as? Double) ?? 0) + ((a["height"] as? Double) ?? 0) / 2
      let cyB = ((b["top"] as? Double) ?? 0) + ((b["height"] as? Double) ?? 0) / 2
      return cyA < cyB
    }
    var rows: [[[String: Any]]] = []
    for line in sorted {
      let top = (line["top"] as? Double) ?? 0
      let height = (line["height"] as? Double) ?? 0
      if let anchor = rows.last?.first {
        let anchorTop = (anchor["top"] as? Double) ?? 0
        let anchorHeight = (anchor["height"] as? Double) ?? 0
        let overlap = min(anchorTop + anchorHeight, top + height) - max(anchorTop, top)
        let shorter = min(anchorHeight, height)
        if shorter > 0 && overlap > shorter * 0.5 {
          rows[rows.count - 1].append(line)
          continue
        }
      }
      rows.append([line])
    }
    return rows.flatMap { row in
      row.sorted { ((($0["left"] as? Double) ?? 0) < (($1["left"] as? Double) ?? 0)) }
    }
  }
}

extension CGImagePropertyOrientation {
  init(_ orientation: UIImage.Orientation) {
    switch orientation {
    case .up: self = .up
    case .upMirrored: self = .upMirrored
    case .down: self = .down
    case .downMirrored: self = .downMirrored
    case .left: self = .left
    case .leftMirrored: self = .leftMirrored
    case .right: self = .right
    case .rightMirrored: self = .rightMirrored
    @unknown default: self = .up
    }
  }
}
