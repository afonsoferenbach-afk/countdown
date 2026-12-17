import SwiftUI
import WidgetKit
import AppIntents

struct ViceEntry: TimelineEntry {
    let date: Date
    let snapshot: Snapshot
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ViceEntry {
        ViceEntry(date: Date(), snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (ViceEntry) -> Void) {
        completion(ViceEntry(date: Date(), snapshot: ViceStore.shared.snapshot(at: Date())))
    }

    /// Now, then each of the next 2 midnights, so a new day starts at 0 with the app closed.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ViceEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var dates = [now]
        for i in 1...2 {
            if let d = calendar.date(byAdding: .day, value: i, to: today) { dates.append(d.addingTimeInterval(1)) }
        }
        let entries = dates.map { ViceEntry(date: $0, snapshot: ViceStore.shared.snapshot(at: $0)) }
        completion(Timeline(entries: entries, policy: .after(dates.last ?? now.addingTimeInterval(86400))))
    }
}

struct ViceWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: ViceEntry

    var body: some View {
        let s = entry.snapshot
        let p = s.theme.palette(scheme)
        Group {
            switch family {
            case .systemSmall: SmallLayout(snapshot: s, palette: p)
            case .systemMedium: MediumLayout(snapshot: s, palette: p)
            case .systemLarge: LargeLayout(snapshot: s, palette: p)
            case .systemExtraLarge: ExtraLargeLayout(snapshot: s, palette: p)
            case .accessoryCircular: CircularView(snapshot: s)
            case .accessoryRectangular: RectangularView(snapshot: s)
            case .accessoryInline: Text("\(s.vice.name): \(s.today) today")
            default: SmallLayout(snapshot: s, palette: p)
            }
        }
        .fontDesign(.monospaced)
        .containerBackground(for: .widget) {
            switch family {
            case .accessoryCircular, .accessoryRectangular, .accessoryInline: Color.clear
            default: p.ground
            }
        }
    }
}

/// Lock Screen, the small circle under the clock.
struct CircularView: View {
    let snapshot: Snapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Text(snapshot.vice.name.split(separator: " ").first.map(String.init) ?? "")
                    .font(.system(size: 11)).lineLimit(1).minimumScaleFactor(0.6)
                Text("\(snapshot.today)")
                    .font(.system(size: 20, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
            }
            .padding(4)
        }
    }
}

/// Lock Screen, the wide one under the clock.
struct RectangularView: View {
    let snapshot: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(snapshot.vice.name).font(.system(size: 15, weight: .semibold)).lineLimit(1)
            Text("\(snapshot.vice.say(snapshot.today)) today").font(.system(size: 15)).lineLimit(1).minimumScaleFactor(0.6)
            Text(snapshot.yesterdayLine).font(.system(size: 15)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ViceWidget: Widget {
    let kind = "ViceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ViceWidgetView(entry: entry)
        }
        .configurationDisplayName("Countdown")
        .description("Tap + to count. Tap the sprite to switch.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
                            .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

/// Control Center, Lock Screen button and Action button: add one without looking.
struct AddHitControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "AddHitControl") {
            ControlWidgetButton(action: AddHitIntent()) {
                Label("Add one", systemImage: "plus")
            }
        }
        .displayName("Add one")
        .description("Count one more for your current vice.")
    }
}

@main
struct ViceWidgets: WidgetBundle {
    var body: some Widget {
        ViceWidget()
        AddHitControl()
    }
}
