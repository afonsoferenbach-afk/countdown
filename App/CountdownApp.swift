import SwiftUI
import WidgetKit

@main
struct CountdownApp: App {
    @StateObject private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
        }
        .onChange(of: scenePhase) { _, phase in
            // The widget may have counted while the app was away.
            if phase == .active { model.refresh() }
        }
    }
}

/// The app's view of the shared store. Every change also refreshes the widgets.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var snapshot: Snapshot
    @Published private(set) var themeID: String
    @Published var customGround: Color
    @Published var customInk: Color

    private let store = ViceStore.shared

    init() {
        snapshot = ViceStore.shared.snapshot()
        themeID = ViceStore.shared.themeID
        customGround = Color(hex: ViceStore.shared.customGround)
        customInk = Color(hex: ViceStore.shared.customInk)
    }

    func refresh() {
        snapshot = store.snapshot()
        themeID = store.themeID
    }

    func add() { store.add(); changed() }
    func undo() { store.undo(); changed() }
    func select(_ vice: Vice) { store.vice = vice; changed() }
    func swap() { store.swap(); changed() }

    func selectTheme(_ id: String) {
        store.themeID = id
        changed()
    }

    /// Saves the 2 custom colors and switches to the custom theme.
    func saveCustom() {
        if let g = customGround.hexValue { store.customGround = g }
        if let i = customInk.hexValue { store.customInk = i }
        store.themeID = "custom"
        changed()
    }

    private func changed() {
        refresh()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

extension Color {
    /// 0xRRGGBB of this color in sRGB, or nil if it cannot be read.
    var hexValue: UInt32? {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        func ch(_ v: CGFloat) -> UInt32 { UInt32(max(0, min(255, (v * 255).rounded()))) }
        return ch(r) << 16 | ch(g) << 8 | ch(b)
    }
}
