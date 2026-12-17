import SwiftUI

/// Pick a color theme. Each choice shows the real small and medium widgets in it.
struct ThemeView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ForEach(Theme.presets) { theme in
                        option(theme, selected: model.themeID == theme.id) { model.selectTheme(theme.id) }
                    }
                    customSection
                }
                .padding(20)
            }
            .navigationTitle("Colors")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .fontDesign(.monospaced)
    }

    private func option(_ theme: Theme, selected: Bool, action: @escaping () -> Void) -> some View {
        let p = theme.palette(scheme)
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(theme.name).font(px(17, .semibold))
                    Spacer()
                    if selected { Image(systemName: "checkmark.circle.fill").font(.system(size: 20)) }
                }
                .foregroundStyle(.primary)
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        preview(width: 158, height: 158, palette: p) { SmallLayout(snapshot: model.snapshot, palette: p) }
                        preview(width: 338, height: 158, palette: p) { MediumLayout(snapshot: model.snapshot, palette: p) }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// A widget drawn at its real size, not tappable here.
    private func preview<V: View>(width: CGFloat, height: CGFloat, palette: Palette, @ViewBuilder _ content: () -> V) -> some View {
        content()
            .padding(16)
            .frame(width: width, height: height)
            .background(palette.ground, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .allowsHitTesting(false)
    }

    private var customSection: some View {
        let theme = Theme.custom(ground: model.customGround.hexValue ?? 0xC4D7A4, ink: model.customInk.hexValue ?? 0x1F3314)
        return VStack(alignment: .leading, spacing: 12) {
            option(theme, selected: model.themeID == "custom") { model.saveCustom() }
            ColorPicker("Screen color", selection: $model.customGround, supportsOpacity: false)
            ColorPicker("Pixel color", selection: $model.customInk, supportsOpacity: false)
            Button { model.saveCustom() } label: {
                Text("Use custom colors").font(px(15, .bold)).frame(maxWidth: .infinity).frame(height: 44)
            }
            .buttonStyle(.borderedProminent)
        }
        .font(px(15))
    }
}
