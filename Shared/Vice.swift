import Foundation

/// The things you can count. Each has a 16 x 7 pixel sprite:
/// D = outline (ink), M = body (mid tone), L = highlight, . = empty.
enum Vice: String, CaseIterable, Codable, Identifiable {
    case vape, pouch, weed, bong

    var id: String { rawValue }

    var name: String {
        switch self {
        case .vape: return "Vape"
        case .pouch: return "Pouches"
        case .weed: return "Weed pen"
        case .bong: return "Bong"
        }
    }

    /// Plural unit, as in "12 hits".
    var unit: String {
        switch self {
        case .vape, .weed: return "hits"
        case .pouch: return "pouches"
        case .bong: return "rips"
        }
    }

    /// Singular unit, as in "1 hit".
    var one: String {
        switch self {
        case .vape, .weed: return "hit"
        case .pouch: return "pouch"
        case .bong: return "rip"
        }
    }

    func say(_ n: Int) -> String { "\(n) \(n == 1 ? one : unit)" }

    /// "Hits today", "Pouches today", ...
    var todayLabel: String { unit.prefix(1).uppercased() + unit.dropFirst() + " today" }

    var next: Vice {
        let all = Vice.allCases
        let i = all.firstIndex(of: self) ?? 0
        return all[(i + 1) % all.count]
    }

    var art: [String] {
        switch self {
        case .vape:
            return ["...........MM.MM",
                    "..........MMMMMM",
                    "...........MMMM.",
                    "DDDDDDDDDD.M....",
                    "DLLMMMMMMDDDD...",
                    "DMMMMMMMMDDD....",
                    "DDDDDDDDDD......"]
        case .pouch:
            return ["...........DDDD.",
                    "...........DLLD.",
                    "...........DDDD.",
                    ".DDDDDDDDDD.....",
                    "DMMMMMMMMMMD....",
                    "DMMLLLLLLMMD....",
                    "DDDDDDDDDDDD...."]
        case .weed:
            return ["..M.M.M.....MM.M",
                    "...MMM.....MMMMM",
                    "....M.......MMM.",
                    "DDDDDDDDDDD.....",
                    "DMMMDLLLLDDDDD..",
                    "DMMMDLLLLDDDDD..",
                    "DDDDDDDDDDD....."]
        case .bong:
            return ["....DD....MM.M..",
                    "....DD...MMMMM..",
                    "....DD.....MMM..",
                    "....DD..DD......",
                    "...DMMDDD.......",
                    "..DMMMMMD.......",
                    "..DDDDDD........"]
        }
    }
}
