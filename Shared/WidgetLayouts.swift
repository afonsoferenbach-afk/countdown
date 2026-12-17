import SwiftUI
import AppIntents

// The Home Screen layouts. They live in Shared so the app can show them as previews too.

/// + button: the main control.
struct AddButton: View {
    let palette: Palette
    var word: String? = nil
    var size: CGFloat = 40

    var body: some View {
        Button(intent: AddHitIntent()) {
            HStack(spacing: 6) {
                Image(systemName: "plus").font(.system(size: word == nil ? 20 : 17, weight: .heavy))
                if let word { Text(word).font(px(15, .bold)) }
            }
            .foregroundStyle(palette.ground)
            .frame(maxWidth: word == nil ? size : .infinity)
            .frame(width: word == nil ? size : nil, height: size)
            .background(palette.ink, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add one")
    }
}

/// Undo arrow: dim and inactive when there is nothing to take back.
struct UndoButton: View {
    let palette: Palette
    let enabled: Bool
    var size: CGFloat = 40

    var body: some View {
        Button(intent: UndoHitIntent()) {
            Image(systemName: "arrow.uturn.backward")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(palette.ink)
                .frame(width: size, height: size)
                .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(palette.ink, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.35)
        .disabled(!enabled)
        .accessibilityLabel("Undo")
    }
}

/// The sprite itself is a button: tap it to switch vice.
struct SwapSprite: View {
    let snapshot: Snapshot
    let palette: Palette
    let height: CGFloat

    var body: some View {
        Button(intent: SwapViceIntent()) {
            SpriteView(vice: snapshot.vice, palette: palette).frame(height: height)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(snapshot.vice.name). Switch to \(snapshot.vice.next.name)")
    }
}

/// "Vape ⇄" with an outline: the visible way to switch, in the larger sizes.
struct SwapWord: View {
    let snapshot: Snapshot
    let palette: Palette

    var body: some View {
        Button(intent: SwapViceIntent()) {
            HStack(spacing: 6) {
                Text(snapshot.vice.name).font(px(15, .semibold)).lineLimit(1)
                Image(systemName: "arrow.left.arrow.right").font(.system(size: 13, weight: .bold))
            }
            .foregroundStyle(palette.ink)
            .padding(.horizontal, 10)
            .frame(height: 32)
            .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(palette.ink, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(snapshot.vice.name). Switch to \(snapshot.vice.next.name)")
    }
}

struct SmallLayout: View {
    let snapshot: Snapshot
    let palette: Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                SwapSprite(snapshot: snapshot, palette: palette, height: 35)
                Spacer(minLength: 4)
                UndoButton(palette: palette, enabled: snapshot.today > 0, size: 32)
            }
            Spacer(minLength: 6)
            HStack(alignment: .bottom, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    PixelNumber(value: snapshot.today, color: palette.ink)
                        .frame(height: 35)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("\(snapshot.vice.unit) today")
                        .font(px(13))
                        .foregroundStyle(palette.gray)
                        .lineLimit(2)
                }
                AddButton(palette: palette, size: 44)
            }
        }
    }
}

struct MediumLayout: View {
    let snapshot: Snapshot
    let palette: Palette

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                SwapSprite(snapshot: snapshot, palette: palette, height: 42)
                Spacer(minLength: 6)
                Text(snapshot.vice.todayLabel).font(px(15)).foregroundStyle(palette.gray).lineLimit(1)
                Spacer(minLength: 4)
                PixelNumber(value: snapshot.today, color: palette.ink)
                    .frame(height: 40)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 0) {
                SwapWord(snapshot: snapshot, palette: palette)
                Spacer(minLength: 6)
                Text(snapshot.yesterdayLine).font(px(13)).foregroundStyle(palette.gray).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 6)
                HStack(spacing: 8) {
                    UndoButton(palette: palette, enabled: snapshot.today > 0)
                    AddButton(palette: palette, word: "Add")
                }
            }
            .frame(width: 140)
        }
    }
}

/// The head of large and extra large: sprite and switch, then the count.
struct HeroBlock: View {
    let snapshot: Snapshot
    let palette: Palette
    var digits: CGFloat = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                SwapSprite(snapshot: snapshot, palette: palette, height: 42)
                Spacer(minLength: 0)
                SwapWord(snapshot: snapshot, palette: palette)
            }
            HStack(alignment: .bottom, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.vice.todayLabel).font(px(15)).foregroundStyle(palette.gray)
                    PixelNumber(value: snapshot.today, color: palette.ink).frame(height: digits)
                }
                Spacer(minLength: 0)
                Text(snapshot.yesterdayLine).font(px(15)).foregroundStyle(palette.gray).lineLimit(1)
            }
        }
    }
}

struct WeekBlock: View {
    let snapshot: Snapshot
    let palette: Palette
    let barHeight: CGFloat

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("This week").font(px(15, .semibold)).foregroundStyle(palette.ink)
                Spacer()
                Text(snapshot.vice.say(snapshot.weekTotal)).font(px(15)).foregroundStyle(palette.gray)
            }
            WeekBars(days: snapshot.week, palette: palette, barHeight: barHeight, vice: snapshot.vice)
        }
    }
}

struct StatsBlock: View {
    let snapshot: Snapshot
    let palette: Palette
    var horizontal = false

    var body: some View {
        let items = [("Total", snapshot.total), ("Best day", snapshot.best), ("Per day", snapshot.perDay)]
        let layout = horizontal ? AnyLayout(HStackLayout(alignment: .top, spacing: 8)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
        layout {
            ForEach(items, id: \.0) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.0).font(px(15)).foregroundStyle(palette.gray)
                    Text("\(item.1)").font(px(20, .bold)).foregroundStyle(palette.ink).lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: horizontal ? .infinity : nil, alignment: .leading)
            }
        }
    }
}

struct LargeLayout: View {
    let snapshot: Snapshot
    let palette: Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HeroBlock(snapshot: snapshot, palette: palette)
            Spacer(minLength: 10)
            WeekBlock(snapshot: snapshot, palette: palette, barHeight: 64)
            Spacer(minLength: 10)
            HStack(spacing: 8) {
                UndoButton(palette: palette, enabled: snapshot.today > 0)
                AddButton(palette: palette, word: "Add one")
            }
        }
    }
}

/// iPad extra large: large's parts on the left, the last 4 weeks and totals on the right.
struct ExtraLargeLayout: View {
    let snapshot: Snapshot
    let palette: Palette

    var body: some View {
        HStack(alignment: .top, spacing: 32) {
            LargeLayout(snapshot: snapshot, palette: palette)
            VStack(alignment: .leading, spacing: 12) {
                Text("Last 4 weeks").font(px(15, .semibold)).foregroundStyle(palette.ink)
                MonthGrid(days: snapshot.month, palette: palette, cell: 26)
                Spacer(minLength: 8)
                StatsBlock(snapshot: snapshot, palette: palette, horizontal: true)
            }
        }
    }
}
