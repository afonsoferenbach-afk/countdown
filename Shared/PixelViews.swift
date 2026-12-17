import SwiftUI

/// The pixel sprite of a vice, 16 x 7 cells, scaled to fit.
struct SpriteView: View {
    let vice: Vice
    let palette: Palette

    var body: some View {
        Canvas { context, size in
            let rows = vice.art
            let cell = min(size.width / 16, size.height / 7)
            let ox = (size.width - cell * 16) / 2
            let oy = (size.height - cell * 7) / 2
            for (r, row) in rows.enumerated() {
                for (c, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "D": color = palette.ink
                    case "M": color = palette.mid
                    case "L": color = palette.lite
                    default: color = nil
                    }
                    guard let color else { continue }
                    // A hair of overlap so no seams show between cells.
                    let rect = CGRect(x: ox + CGFloat(c) * cell, y: oy + CGFloat(r) * cell,
                                      width: cell + 0.5, height: cell + 0.5)
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .aspectRatio(16.0 / 7.0, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Pixel \(vice.name.lowercased())")
    }
}

/// A number in chunky 3 x 5 pixel digits.
struct PixelNumber: View {
    let value: Int
    let color: Color

    private static let font: [Character: [Int]] = [
        "0": [7, 5, 5, 5, 7], "1": [2, 6, 2, 2, 7], "2": [7, 1, 7, 4, 7], "3": [7, 1, 7, 1, 7],
        "4": [5, 5, 7, 1, 1], "5": [7, 4, 7, 1, 7], "6": [7, 4, 7, 5, 7], "7": [7, 1, 1, 1, 1],
        "8": [7, 5, 7, 5, 7], "9": [7, 5, 7, 1, 7],
    ]

    private var chars: [Character] { Array(String(max(0, value))) }
    private var columns: Int { chars.count * 4 - 1 }

    var body: some View {
        Canvas { context, size in
            let cell = min(size.width / CGFloat(columns), size.height / 5)
            for (i, ch) in chars.enumerated() {
                let rows = Self.font[ch] ?? [0, 0, 0, 0, 0]
                for r in 0..<5 {
                    for b in 0..<3 where (rows[r] >> (2 - b)) & 1 == 1 {
                        let rect = CGRect(x: CGFloat(i * 4 + b) * cell, y: CGFloat(r) * cell,
                                          width: cell + 0.5, height: cell + 0.5)
                        context.fill(Path(rect), with: .color(color))
                    }
                }
            }
        }
        .aspectRatio(CGFloat(columns) / 5, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("\(value)")
    }
}

/// This week: one block bar per day, as tall as the day's count.
/// A day with none is a small dot; days still to come are faint dots.
struct WeekBars: View {
    let days: [DayCount]
    let palette: Palette
    let barHeight: CGFloat
    let vice: Vice

    var body: some View {
        let top = max(days.map(\.count).max() ?? 1, 1)
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(days) { d in
                VStack(spacing: 4) {
                    Text("\(d.count)")
                        .font(px(13, d.isToday ? .bold : .regular))
                        .foregroundStyle(d.isToday ? palette.ink : palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .opacity(d.isFuture ? 0 : 1)
                    ZStack(alignment: .bottom) {
                        Color.clear
                        Rectangle()
                            .fill(d.count > 0 ? (d.isToday ? palette.ink : palette.mid) : (d.isToday ? palette.ink : palette.faint))
                            .frame(width: d.count > 0 ? 18 : 6,
                                   height: d.count > 0 ? max(6, barHeight * CGFloat(d.count) / CGFloat(top)) : 6)
                    }
                    .frame(height: barHeight)
                    Text(d.letter)
                        .font(px(13, d.isToday ? .bold : .regular))
                        .foregroundStyle(d.isToday ? palette.ink : palette.gray)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(d.date.formatted(.dateTime.weekday(.wide))), \(vice.say(d.count))")
            }
        }
    }
}

/// The last 4 weeks as a grid of pixels, darker for more.
struct MonthGrid: View {
    let days: [Int?]
    let palette: Palette
    let cell: CGFloat

    var body: some View {
        let top = max(days.compactMap { $0 }.max() ?? 1, 1)
        Grid(horizontalSpacing: cell * 0.2, verticalSpacing: cell * 0.2) {
            ForEach(0..<4, id: \.self) { w in
                GridRow {
                    ForEach(0..<7, id: \.self) { i in
                        let v = days[w * 7 + i]
                        Rectangle()
                            .fill(v.map { $0 > 0 ? palette.ink.opacity(0.3 + 0.7 * Double($0) / Double(top)) : palette.faint }
                                  ?? palette.faint.opacity(0.5))
                            .frame(width: cell, height: cell)
                    }
                }
            }
        }
        .accessibilityLabel("The last 4 weeks")
    }
}
