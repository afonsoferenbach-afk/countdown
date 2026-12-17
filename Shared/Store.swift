import Foundation

/// The app and the widget share their data through an App Group.
enum AppGroup {
    static let id: String = (Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String)
        ?? "group.com.example.countdown"
    static let defaults: UserDefaults = UserDefaults(suiteName: id) ?? .standard
}

/// One day of the week strip.
struct DayCount: Identifiable {
    let id: String
    let date: Date
    let count: Int
    let isToday: Bool
    let isFuture: Bool
    let letter: String
}

/// Everything a screen or widget needs to draw, worked out at one moment.
struct Snapshot {
    let vice: Vice
    let date: Date
    let today: Int
    /// nil while there is no history before today.
    let yesterday: Int?
    let week: [DayCount]
    let weekTotal: Int
    /// The last 4 full weeks, day by day. nil = a day still to come.
    let month: [Int?]
    let total: Int
    let best: Int
    let perDay: Int
    let theme: Theme

    var yesterdayLine: String { yesterday.map { "Yesterday \($0)" } ?? "First day" }

    static var sample: Snapshot {
        ViceStore.shared.snapshot(at: Date())
    }
}

/// Counts per vice, per day ("yyyy-MM-dd" -> count), saved as JSON.
final class ViceStore {
    static let shared = ViceStore()

    private let defaults = AppGroup.defaults
    private let logsKey = "logs.v1"
    private let viceKey = "vice.v1"
    private let themeKey = "theme.v1"
    private let customGroundKey = "custom.ground.v1"
    private let customInkKey = "custom.ink.v1"

    private var calendar: Calendar { Calendar.current }

    // MARK: Days

    func key(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private func day(_ offset: Int, from date: Date) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: date)) ?? date
    }

    // MARK: Settings

    var vice: Vice {
        get { Vice(rawValue: defaults.string(forKey: viceKey) ?? "") ?? .vape }
        set { defaults.set(newValue.rawValue, forKey: viceKey) }
    }

    var themeID: String {
        get { defaults.string(forKey: themeKey) ?? "lcd" }
        set { defaults.set(newValue, forKey: themeKey) }
    }

    var customGround: UInt32 {
        get { (defaults.object(forKey: customGroundKey) as? Int).map { UInt32($0) } ?? 0xC4D7A4 }
        set { defaults.set(Int(newValue), forKey: customGroundKey) }
    }

    var customInk: UInt32 {
        get { (defaults.object(forKey: customInkKey) as? Int).map { UInt32($0) } ?? 0x1F3314 }
        set { defaults.set(Int(newValue), forKey: customInkKey) }
    }

    var theme: Theme {
        if themeID == "custom" { return .custom(ground: customGround, ink: customInk) }
        return Theme.presets.first { $0.id == themeID } ?? Theme.presets[0]
    }

    // MARK: Counts

    private func loadLogs() -> [String: [String: Int]] {
        guard let data = defaults.data(forKey: logsKey),
              let logs = try? JSONDecoder().decode([String: [String: Int]].self, from: data) else { return [:] }
        return logs
    }

    private func saveLogs(_ logs: [String: [String: Int]]) {
        if let data = try? JSONEncoder().encode(logs) { defaults.set(data, forKey: logsKey) }
    }

    func log(_ vice: Vice) -> [String: Int] { loadLogs()[vice.rawValue] ?? [:] }

    func count(_ vice: Vice, on date: Date) -> Int { log(vice)[key(date)] ?? 0 }

    func add(_ vice: Vice? = nil, at date: Date = Date()) {
        let v = vice ?? self.vice
        var logs = loadLogs()
        var log = logs[v.rawValue] ?? [:]
        let k = key(date)
        log[k] = min(9999, (log[k] ?? 0) + 1)
        logs[v.rawValue] = log
        saveLogs(logs)
    }

    func undo(_ vice: Vice? = nil, at date: Date = Date()) {
        let v = vice ?? self.vice
        var logs = loadLogs()
        var log = logs[v.rawValue] ?? [:]
        let k = key(date)
        guard let n = log[k], n > 0 else { return }
        log[k] = n - 1
        logs[v.rawValue] = log
        saveLogs(logs)
    }

    func swap() { vice = vice.next }

    // MARK: Snapshot

    func snapshot(at date: Date = Date()) -> Snapshot {
        let v = vice
        let log = self.log(v)
        let todayKey = key(date)
        let n = log[todayKey] ?? 0
        let hasPast = log.keys.contains { $0 < todayKey }
        let yesterday = hasPast ? (log[key(day(-1, from: date))] ?? 0) : nil

        // This week, by the calendar's first weekday.
        let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
        let letters = calendar.veryShortStandaloneWeekdaySymbols
        let week: [DayCount] = (0..<7).map { i in
            let d = calendar.date(byAdding: .day, value: i, to: start) ?? start
            let k = key(d)
            let future = k > todayKey
            return DayCount(id: k, date: d, count: future ? 0 : (log[k] ?? 0), isToday: k == todayKey,
                            isFuture: future, letter: letters[calendar.component(.weekday, from: d) - 1])
        }
        let weekTotal = week.reduce(0) { $0 + $1.count }

        // 4 weeks: the 3 before this one, and this one.
        let first = calendar.date(byAdding: .day, value: -21, to: start) ?? start
        let month: [Int?] = (0..<28).map { i in
            let d = calendar.date(byAdding: .day, value: i, to: first) ?? first
            let k = key(d)
            return k > todayKey ? nil : (log[k] ?? 0)
        }

        // Totals since the first logged day.
        let past = log.filter { $0.key <= todayKey }
        let total = past.values.reduce(0, +)
        let best = past.values.max() ?? 0
        var days = 1
        if let firstKey = past.keys.min(), let firstDate = Self.parse(firstKey) {
            days = max(1, (calendar.dateComponents([.day], from: calendar.startOfDay(for: firstDate),
                                                   to: calendar.startOfDay(for: date)).day ?? 0) + 1)
        }
        let perDay = Int((Double(total) / Double(days)).rounded())

        return Snapshot(vice: v, date: date, today: n, yesterday: yesterday, week: week, weekTotal: weekTotal,
                        month: month, total: total, best: best, perDay: perDay, theme: theme)
    }

    private static func parse(_ key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar.current.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
