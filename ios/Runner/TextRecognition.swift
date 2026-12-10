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
      guard call.method == "recognize",
        let path = call.arguments as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          let lines = try recognize(path: path)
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

    let observations = request.results ?? []
    var lines: [[String: Any]] = []
    for observation in observations {
      guard let candidate = observation.topCandidates(1).first else { continue }
      let text = candidate.string.trimmingCharacters(in: .whitespacesAndNewlines)
      if text.isEmpty { continue }
      // Vision boxes are normalised with a bottom-left origin; Dart wants
      // top-left.
      let box = observation.boundingBox
      lines.append([
        "text": text,
        "left": Double(box.minX),
        "top": Double(1.0 - box.maxY),
        "width": Double(box.width),
        "height": Double(box.height),
      ])
    }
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
