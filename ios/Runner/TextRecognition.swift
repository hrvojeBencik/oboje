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
        recognize(path: path) { lines, error in
          DispatchQueue.main.async {
            if let error = error {
              result(
                FlutterError(
                  code: "recognition_failed",
                  message: error.localizedDescription,
                  details: nil))
            } else {
              result(lines)
            }
          }
        }
      }
    }
  }

  private static func recognize(
    path: String,
    completion: @escaping ([[String: Any]]?, Error?) -> Void
  ) {
    guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
      completion([], nil)
      return
    }
    let request = VNRecognizeTextRequest { request, error in
      if let error = error {
        completion(nil, error)
        return
      }
      let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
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
      completion(lines, nil)
    }
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    if #available(iOS 16.0, *) {
      request.automaticallyDetectsLanguage = true
    }
    let orientation = CGImagePropertyOrientation(image.imageOrientation)
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
    do {
      try handler.perform([request])
    } catch {
      completion(nil, error)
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
