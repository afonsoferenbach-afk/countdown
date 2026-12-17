import SwiftUI

/// The 4 colors a theme is made of, resolved for light or dark mode.
struct Palette {
    let ground: Color   // the screen
    let ink: Color      // outlines, digits, text
    let mid: Color      // sprite body, past bars
    let lite: Color     // sprite highlight

    var gray: Color { ink.opacity(0.72) }
    var muted: Color { ink.opacity(0.6) }
    var faint: Color { ink.opacity(0.2) }
}

/// A color theme. Colors are 0xRRGGBB, in the order ground, ink, mid, lite.
struct Theme: Identifiable, Hashable {
    let id: String
    let name: String
    let light: [UInt32]
    let dark: [UInt32]

    func palette(_ scheme: ColorScheme) -> Palette {
        let c = (scheme == .dark ? dark : light).map(Color.init(hex:))
        return Palette(ground: c[0], ink: c[1], mid: c[2], lite: c[3])
    }

    static let presets: [Theme] = [
        Theme(id: "lcd", name: "LCD Green",
              light: [0xC4D7A4, 0x1F3314, 0x5E7D2C, 0xEEF6DC],
              dark: [0x141C0E, 0xC4D7A4, 0x7C9A48, 0x2E4420]),
        Theme(id: "pocket", name: "Pocket Gray",
              light: [0xD3D6CC, 0x23262A, 0x6B7068, 0xF2F3EE],
              dark: [0x15171A, 0xD3D6CC, 0x7E847A, 0x2C3036]),
        Theme(id: "berry", name: "Berry",
              light: [0xD9C8F0, 0x2A1747, 0x7650B0, 0xF4EEFC],
              dark: [0x160E24, 0xD9C8F0, 0x9273C9, 0x2E1F4A]),
        Theme(id: "cherry", name: "Cherry",
              light: [0xF6C9CF, 0x4A0E19, 0xB83246, 0xFDEFF1],
              dark: [0x220A0F, 0xF6C9CF, 0xD0566A, 0x451A22]),
        Theme(id: "ocean", name: "Ocean",
              light: [0xBFE3F2, 0x0B2E44, 0x2D7DA8, 0xEAF7FC],
              dark: [0x08161F, 0xBFE3F2, 0x4C9BC6, 0x173548]),
        Theme(id: "amber", name: "Amber",
              light: [0xF5DFA0, 0x3D2A05, 0xA8740F, 0xFFF6DB],
              dark: [0x1E1504, 0xF5DFA0, 0xC99A35, 0x3D2C0C]),
    ]

    /// A theme from 2 colors that the person picks: the screen and the pixels.
    /// The mid tone and the highlight are mixed from them. Same in light and dark mode.
    static func custom(ground: UInt32, ink: UInt32) -> Theme {
        let mid = mix(ground, ink, 0.55)
        let lite = mix(ground, 0xFFFFFF, 0.6)
        let colors = [ground, ink, mid, lite]
        return Theme(id: "custom", name: "Custom", light: colors, dark: colors)
    }

    static func mix(_ a: UInt32, _ b: UInt32, _ t: Double) -> UInt32 {
        func ch(_ v: UInt32, _ shift: UInt32) -> Double { Double((v >> shift) & 0xFF) }
        var out: UInt32 = 0
        for shift in [UInt32(16), 8, 0] {
            let v = ch(a, shift) + (ch(b, shift) - ch(a, shift)) * t
            out |= UInt32(max(0, min(255, v.rounded()))) << shift
        }
        return out
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

/// Monospaced system font: the 8-bit voice of the app.
func px(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
    .system(size: size, weight: weight, design: .monospaced)
}
