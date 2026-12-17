import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme
    @State private var showThemes = false
    @State private var taps = 0

    var body: some View {
        let s = model.snapshot
        let p = s.theme.palette(scheme)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header(p)
                counter(s, p)
                controls(s, p)
                vicePicker(s, p)
                WeekBlock(snapshot: s, palette: p, barHeight: 90)
                StatsBlock(snapshot: s, palette: p, horizontal: true)
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(p.ground.ignoresSafeArea())
        .fontDesign(.monospaced)
        .tint(p.ink)
        .sensoryFeedback(.impact(weight: .medium), trigger: taps)
        .sheet(isPresented: $showThemes) {
            ThemeView().environmentObject(model)
        }
    }

    private func header(_ p: Palette) -> some View {
        HStack {
            Text("Countdown").font(px(20, .bold)).foregroundStyle(p.ink)
            Spacer()
            Button { showThemes = true } label: {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(p.ink)
                    .frame(width: 44, height: 44)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(p.ink, lineWidth: 2))
            }
            .accessibilityLabel("Colors")
        }
    }

    private func counter(_ s: Snapshot, _ p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Button { model.swap() } label: {
                SpriteView(vice: s.vice, palette: p).frame(height: 90)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(s.vice.name). Switch to \(s.vice.next.name)")

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(s.vice.todayLabel).font(px(17)).foregroundStyle(p.gray)
                    PixelNumber(value: s.today, color: p.ink).frame(height: 90)
                }
                Spacer(minLength: 8)
                Text(s.yesterdayLine).font(px(15)).foregroundStyle(p.gray)
            }
        }
    }

    private func controls(_ s: Snapshot, _ p: Palette) -> some View {
        HStack(spacing: 12) {
            Button { model.undo(); taps += 1 } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(p.ink)
                    .frame(width: 64, height: 64)
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(p.ink, lineWidth: 3))
            }
            .disabled(s.today == 0)
            .opacity(s.today == 0 ? 0.35 : 1)
            .accessibilityLabel("Undo")

            Button { model.add(); taps += 1 } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus").font(.system(size: 24, weight: .heavy))
                    Text("Add one").font(px(20, .bold))
                }
                .foregroundStyle(p.ground)
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .background(p.ink, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
        .buttonStyle(.plain)
    }

    private func vicePicker(_ s: Snapshot, _ p: Palette) -> some View {
        HStack(spacing: 8) {
            ForEach(Vice.allCases) { v in
                let on = v == s.vice
                Button { model.select(v) } label: {
                    VStack(spacing: 6) {
                        SpriteView(vice: v, palette: p).frame(height: 22)
                        Text(v.name).font(px(12, on ? .bold : .regular)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(p.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(on ? p.lite.opacity(0.7) : Color.clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(p.ink.opacity(on ? 1 : 0.25), lineWidth: on ? 2 : 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(v.name)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}
