import SwiftUI

/// Oboje brand tokens (design-system/tokens.json): cobalt #1F4BFF, dark
/// background #070A14, Schibsted Grotesk.
enum Brand {
    static let cobalt = Color(red: 0x1F / 255, green: 0x4B / 255, blue: 0xFF / 255)
    static let accentTextDark = Color(red: 0x8F / 255, green: 0xA6 / 255, blue: 0xFF / 255)
    static let accentSoftDark = Color(red: 0x18 / 255, green: 0x22 / 255, blue: 0x4A / 255)
    static let accentSoftLight = Color(red: 0xE6 / 255, green: 0xEC / 255, blue: 0xFF / 255)
    static let bgDark = Color(red: 0x07 / 255, green: 0x0A / 255, blue: 0x14 / 255)
    static let bgLight = Color(red: 0xF3 / 255, green: 0xF5 / 255, blue: 0xFA / 255)
    static let lineDark = Color(red: 0x23 / 255, green: 0x2B / 255, blue: 0x42 / 255)
    static let lineLight = Color(red: 0xDC / 255, green: 0xE1 / 255, blue: 0xEC / 255)
    static let textDark = Color(red: 0xF3 / 255, green: 0xF5 / 255, blue: 0xFA / 255)
    static let textLight = Color(red: 0x0A / 255, green: 0x0F / 255, blue: 0x1F / 255)
    static let mutedDark = Color(red: 0x8D / 255, green: 0x97 / 255, blue: 0xB0 / 255)
    static let mutedLight = Color(red: 0x5F / 255, green: 0x6B / 255, blue: 0x85 / 255)

    /// Schibsted Grotesk (bundled via UIAppFonts); falls back to the system
    /// font if the file could not be registered.
    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom("SchibstedGrotesk-Regular", size: size).weight(weight)
    }
}

/// The two open arcs of the app icon (tool/brand/oboje_mark.py): radius 213,
/// stroke 100, centres offset by (213.5, 85.5) in a 1024 grid.
struct OboejeMark: View {
    var color: Color

    private let radius = 213.0
    private let stroke = 100.0
    private let dx = 213.5
    private let dy = 85.5

    var body: some View {
        let extentX = 2 * (dx + radius + stroke / 2)
        let extentY = 2 * (dy + radius + stroke / 2)
        Canvas { context, size in
            let u = size.width / extentX
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let style = StrokeStyle(lineWidth: stroke * u, lineCap: .round)
            func arc(_ centre: CGPoint, start: Double) {
                var path = Path()
                path.addArc(
                    center: centre, radius: radius * u,
                    startAngle: .degrees(start), endAngle: .degrees(start + 270),
                    clockwise: false)
                context.stroke(path, with: .color(color), style: style)
            }
            arc(CGPoint(x: c.x - dx * u, y: c.y - dy * u), start: 90)
            arc(CGPoint(x: c.x + dx * u, y: c.y + dy * u), start: -90)
        }
        .aspectRatio(extentX / extentY, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
