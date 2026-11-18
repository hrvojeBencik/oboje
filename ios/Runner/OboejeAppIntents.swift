import AppIntents
import UIKit

// Siri / Shortcuts / Spotlight entry points (iOS 16+). Each intent only
// opens the matching `oboje://` link in the app; the Dart side
// (lib/features/shortcuts/domain/deep_link_parser.dart) turns it into the
// action. The same URLs work from Safari, Shortcuts "Open URL" and widgets.

@available(iOS 16.0, *)
enum OboejeLink {
  /// `oboje://<host>[?query]`
  static func url(_ host: String, query: [URLQueryItem] = []) -> URL? {
    var components = URLComponents()
    components.scheme = "oboje"
    components.host = host
    if !query.isEmpty {
      components.queryItems = query
      // `URLComponents` leaves "+" as is, which a query parser reads as a
      // space; escape it so "2+1 milk" survives.
      components.percentEncodedQuery = components.percentEncodedQuery?
        .replacingOccurrences(of: "+", with: "%2B")
    }
    return components.url
  }

  @MainActor
  static func open(_ url: URL?) {
    guard let url else { return }
    UIApplication.shared.open(url, options: [:], completionHandler: nil)
  }
}

@available(iOS 16.0, *)
struct AddItemIntent: AppIntent {
  static var title: LocalizedStringResource = "Add to list"
  static var description = IntentDescription("Add an item to one of your shared lists.")
  static var openAppWhenRun: Bool = true

  @Parameter(title: "Item", requestValueDialog: IntentDialog("What should I add?"))
  var item: String

  static var parameterSummary: some ParameterSummary {
    Summary("Add \(\.$item) to a list")
  }

  @MainActor
  func perform() async throws -> some IntentResult {
    let text = item.trimmingCharacters(in: .whitespacesAndNewlines)
    let query = text.isEmpty ? [] : [URLQueryItem(name: "text", value: text)]
    OboejeLink.open(OboejeLink.url("add-item", query: query))
    return .result()
  }
}

@available(iOS 16.0, *)
struct LogExpenseIntent: AppIntent {
  static var title: LocalizedStringResource = "Log expense"
  static var description = IntentDescription("Open the add-expense sheet.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    OboejeLink.open(OboejeLink.url("expense"))
    return .result()
  }
}

@available(iOS 16.0, *)
struct AddEventIntent: AppIntent {
  static var title: LocalizedStringResource = "Add event"
  static var description = IntentDescription("Open the add-event sheet.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    OboejeLink.open(OboejeLink.url("event"))
    return .result()
  }
}

@available(iOS 16.0, *)
struct StartShoppingIntent: AppIntent {
  static var title: LocalizedStringResource = "Start shopping"
  static var description = IntentDescription("Open shopping mode for your most recent list.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    OboejeLink.open(OboejeLink.url("shopping"))
    return .result()
  }
}

// Siri phrases and short titles are translated through
// ios/Runner/<code>.lproj/AppShortcuts.strings (Runner target). An
// AppShortcuts.xcstrings catalog would be the modern form, but Xcode only
// accepts it for iOS 17+ and Runner deploys to iOS 15, so the legacy
// .strings files are used. The English text in the phrases below is the
// KEY, with `\(.applicationName)` written as `${applicationName}`. Add a
// language with `ruby tool/add_siri_language.rb <code>`, then translate the
// values (keys stay English; every phrase must keep the application name).
//
// Siri supports de, fr, es, it, tr and pt (Brazil) among the app's languages;
// it does NOT support hr (Croatian), so a Croatian entry would never be used.
// Intent titles/parameters ("Add to list", "Item", ...) live in
// Localizable.strings when they are translated; not set up yet.
@available(iOS 16.0, *)
struct OboejeShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: AddItemIntent(),
      phrases: [
        "Add to \(.applicationName)",
        "Add an item to \(.applicationName)",
        "Add something to my list in \(.applicationName)",
      ],
      shortTitle: "Add to list",
      systemImageName: "text.badge.plus"
    )
    AppShortcut(
      intent: LogExpenseIntent(),
      phrases: [
        "Log an expense in \(.applicationName)",
        "Add an expense to \(.applicationName)",
      ],
      shortTitle: "Log expense",
      systemImageName: "creditcard"
    )
    AppShortcut(
      intent: AddEventIntent(),
      phrases: [
        "Add an event to \(.applicationName)",
        "Add an event in \(.applicationName)",
      ],
      shortTitle: "Add event",
      systemImageName: "calendar.badge.plus"
    )
    AppShortcut(
      intent: StartShoppingIntent(),
      phrases: [
        "Start shopping in \(.applicationName)",
        "Open shopping mode in \(.applicationName)",
      ],
      shortTitle: "Start shopping",
      systemImageName: "cart"
    )
  }
}
