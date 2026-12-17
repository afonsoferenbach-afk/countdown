import AppIntents
import WidgetKit

/// + : count one more for the current vice.
struct AddHitIntent: AppIntent {
    static let title: LocalizedStringResource = "Add one"
    static let description = IntentDescription("Count one more for your current vice.")

    func perform() async throws -> some IntentResult {
        ViceStore.shared.add()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Undo: take the last one of today back.
struct UndoHitIntent: AppIntent {
    static let title: LocalizedStringResource = "Undo last"
    static let description = IntentDescription("Take back the last one counted today.")

    func perform() async throws -> some IntentResult {
        ViceStore.shared.undo()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Tap the sprite: switch to the next vice.
struct SwapViceIntent: AppIntent {
    static let title: LocalizedStringResource = "Switch vice"
    static let description = IntentDescription("Switch between vape, pouches, weed pen and bong.")

    func perform() async throws -> some IntentResult {
        ViceStore.shared.swap()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
