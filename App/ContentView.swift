import SwiftUI
import AppKit

struct ContentView: View {
    @EnvironmentObject var model: FanModel
    @ObservedObject private var updater = Updater.shared

    private let p = Palette.ember
    private var s: Strings { model.strings }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header.padding(.horizontal, 10).padding(.top, 8).padding(.bottom, 4)
            Card { temperatureSection }
            Card { fansSection }
            SectionLabel(text: s.mode).padding(.leading, 16).padding(.top, 6)
            Card { modeSection }
            if !model.helperRunning || model.helperOutdated || model.helperError != nil {
                Card { helperSection }
            }
            if let release = updater.available {
                Button(updater.state == .installing ? s.updating : s.updateTo(release.version), action: updater.install)
                    .buttonStyle(AccentButtonStyle(filled: true))
                    .disabled(updater.state == .installing)
                    .frame(maxWidth: .infinity)
            }
            HStack(spacing: 8) {
                FooterButton(title: s.settings, systemImage: "gearshape") { SettingsWindow.shared.show(model: model) }
                FooterButton(title: s.quit, systemImage: "power") { NSApp.terminate(nil) }
            }
            .padding(.top, 4)
        }
        .padding(p.windowInset)
        .frame(width: 380)
        .foregroundStyle(p.text)
        .background(p.background.opacity(1 - model.transparency))
        .background(WindowRounder(radius: p.windowRadius))
        .environment(\.strings, s)
        .environment(\.liquidGlass, model.liquidGlass)
        .environment(\.surfaceOpacity, 1 - model.transparency)
        .preferredColorScheme(.dark)
        .background(WindowVisibilityReader { model.setVisible($0) })
        .onAppear { model.setVisible(true) }
        .onDisappear { model.setVisible(false) }
    }

    private var header: some View {
        HStack(spacing: 10) {
            if let icon = NSApp.applicationIconImage {
                Image(nsImage: icon).resizable().frame(width: 34, height: 34)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("FanControl").font(.system(size: 15, weight: .bold))
                Text(s.subtitle).font(.system(size: 11)).foregroundStyle(p.text3)
            }
        }
    }

    private var divider: some View { Rectangle().fill(p.cardStroke).frame(height: 1) }

    private var temperatureSection: some View {
        VStack(spacing: 16) {
            TemperatureGauge(temperature: model.temperature, threshold: model.config.threshold,
                             cooling: model.cooling, mode: model.config.mode, rpm: model.config.smartRPM)
                .frame(maxWidth: .infinity)
            Sparkline(values: model.history, threshold: model.config.threshold)
                .frame(height: 34)
        }
        .padding(16)
    }

    private var fansSection: some View {
        HStack(spacing: 16) {
            ForEach(Array(model.fans.enumerated()), id: \.element.id) { index, fan in
                if index > 0 { Rectangle().fill(p.cardStroke).frame(width: 1) }
                FanColumn(fan: fan)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(16)
    }

    private var modeSection: some View {
        VStack(spacing: 14) {
            ModePicker(mode: $model.config.mode)
            divider
            VStack(spacing: 10) {
                sliderRow(s.turnOnAt, "\(Int(model.config.threshold)) °C",
                          LevelSlider(title: s.turnOnAt, value: model.config.threshold, range: 50...95, step: 1) {
                              model.config.threshold = $0
                          })
                sliderRow(s.fanSpeed, "\(Int(model.config.smartRPM)) \(s.rpm)",
                          LevelSlider(title: s.fanSpeed, value: model.config.smartRPM, range: rpmRange, step: 100) {
                              model.config.rpm = $0
                          })
            }
            .opacity(model.config.mode == .smart ? 1 : 0.4)
            .disabled(model.config.mode != .smart)
        }
        .padding(16)
    }

    private var rpmRange: ClosedRange<Double> {
        let lower = ((model.fans.first?.minRPM ?? 2300) / 100).rounded(.up) * 100
        return lower...max(lower + 100, model.fans.first?.maxRPM ?? 6800)
    }

    private func sliderRow(_ title: String, _ value: String, _ slider: LevelSlider) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title).font(.system(size: 13, weight: .medium))
                Spacer()
                Text(value).font(p.number(12)).monospacedDigit().foregroundStyle(p.text2)
            }
            slider
        }
    }

    private var helperSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !model.helperRunning {
                Text(s.helperNeeded)
                    .font(.system(size: 11)).foregroundStyle(p.text3)
                    .fixedSize(horizontal: false, vertical: true)
                helperButton(model.busy ? s.installing : s.enableControl)
            } else if model.helperOutdated {
                helperButton(model.busy ? s.updating : s.helperOutdated)
            }
            if let err = model.helperError {
                Text(err).font(.system(size: 11)).foregroundStyle(p.danger)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    private func helperButton(_ title: String) -> some View {
        Button(title, action: model.installHelper)
            .buttonStyle(AccentButtonStyle(filled: true))
            .disabled(model.busy)
    }
}

struct TemperatureGauge: View {
    let temperature: Double?
    let threshold: Double
    let cooling: Bool
    let mode: FanConfig.Mode
    let rpm: Double
    @Environment(\.palette) private var p
    @Environment(\.strings) private var s

    private let minT = 30.0, maxT = 105.0
    private let arc = 0.75

    private func fraction(_ t: Double) -> Double { max(0, min(1, (t - minT) / (maxT - minT))) }

    private var statusText: String {
        if cooling { return mode == .max ? s.fansAtMax : s.cooling(rpm) }
        switch mode {
        case .smart: return s.threshold(threshold)
        case .max: return s.maxMode
        case .system: return s.macOSControls
        }
    }

    var body: some View {
        let t = temperature ?? minT
        ZStack {
            Circle().trim(from: 0, to: arc)
                .stroke(p.track, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle().trim(from: 0, to: arc * fraction(t))
                .stroke(cooling ? p.accent : p.text, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(135))
                .animation(.easeInOut(duration: 0.8), value: t)

            Circle().fill(p.accent)
                .frame(width: 12, height: 12)
                .offset(y: -80)
                .rotationEffect(.degrees(-135 + 270 * fraction(threshold)))
                .opacity(mode == .smart ? 1 : 0)
                .animation(.spring, value: threshold)

            VStack(spacing: 2) {
                Text(s.cpu.uppercased()).font(p.label()).tracking(1.5)
                    .foregroundStyle(p.text3)
                Text(temperature.map { String(format: "%.0f°", $0) } ?? "—")
                    .font(p.number(52)).monospacedDigit()
                    .tracking(-2)
                    .contentTransition(.numericText())
                    .animation(.default, value: Int(t))
                HStack(spacing: 5) {
                    Circle().fill(cooling ? p.accent : p.text3).frame(width: 6, height: 6)
                    Text(statusText)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .font(.system(size: 11))
                .foregroundStyle(cooling ? p.accent : p.text2)
                .frame(maxWidth: 136)
            }
        }
        .frame(width: 176, height: 176)
        .padding(.top, 4)
        .padding(.bottom, -18)
    }
}

struct Sparkline: View {
    let values: [Double]
    let threshold: Double
    @Environment(\.palette) private var p

    var body: some View {
        GeometryReader { geo in
            let lo = min(values.min() ?? 40, threshold) - 3
            let hi = max(values.max() ?? 80, threshold) + 3
            let y = { (v: Double) in geo.size.height * (1 - (v - lo) / (hi - lo)) }
            let step = geo.size.width / CGFloat(max(1, 89))
            let pts = values.enumerated().map { CGPoint(x: geo.size.width - CGFloat(values.count - 1 - $0.offset) * step, y: y($0.element)) }
            ZStack(alignment: .top) {
                Rectangle().fill(p.accent.opacity(0.14))
                    .frame(height: max(0, y(threshold)))
                    .frame(maxHeight: .infinity, alignment: .top)
                Path { path in path.move(to: .init(x: 0, y: y(threshold))); path.addLine(to: .init(x: geo.size.width, y: y(threshold))) }
                    .stroke(p.accent.opacity(0.45), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                if pts.count > 1 {
                    Path { path in path.addLines(pts) }
                        .stroke(p.text, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }
}

struct FanColumn: View {
    let fan: FanReading
    @Environment(\.palette) private var p
    @Environment(\.strings) private var s

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SpinningFan(rpm: fan.rpm)
                Spacer()
                SectionLabel(text: s.fan(fan.id + 1))
            }
            Text("\(Int(fan.rpm))").font(p.number(20)).monospacedDigit()
            + Text(" \(s.rpm)").font(.system(size: 11)).foregroundColor(p.text3)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(p.track)
                    Capsule().fill(p.text).frame(width: max(6, g.size.width * fan.load))
                        .animation(.easeInOut(duration: 0.8), value: fan.load)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
    }
}

struct SpinningFan: View {
    let rpm: Double
    @EnvironmentObject var model: FanModel
    @Environment(\.palette) private var p

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !model.isVisible)) { ctx in
            Image(systemName: "fanblades.fill")
                .font(.system(size: 18))
                .foregroundStyle(p.text2)
                .rotationEffect(.degrees(rotation(at: ctx.date)))
        }
    }

    private func rotation(at date: Date) -> Double {
        (date.timeIntervalSinceReferenceDate * rpm / 1000 * 360).truncatingRemainder(dividingBy: 360)
    }
}

struct WindowVisibilityReader: NSViewRepresentable {
    let onChange: (Bool) -> Void

    func makeNSView(context: Context) -> NSView { Tracker(onChange: onChange) }
    func updateNSView(_ nsView: NSView, context: Context) {}

    final class Tracker: NSView {
        let onChange: (Bool) -> Void
        private var observer: NSObjectProtocol?

        init(onChange: @escaping (Bool) -> Void) {
            self.onChange = onChange
            super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { fatalError() }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let observer { NotificationCenter.default.removeObserver(observer) }
            guard let window else { onChange(false); return }
            observer = NotificationCenter.default.addObserver(
                forName: NSWindow.didChangeOcclusionStateNotification, object: window, queue: .main
            ) { [weak self] _ in
                guard let self, let window = self.window else { return }
                self.onChange(window.occlusionState.contains(.visible))
            }
        }

        deinit { if let observer { NotificationCenter.default.removeObserver(observer) } }
    }
}

struct ModePicker: View {
    @Binding var mode: FanConfig.Mode
    @Namespace private var ns
    @Environment(\.palette) private var p
    @Environment(\.strings) private var s

    private var items: [(FanConfig.Mode, String, String)] {
        [(.system, s.modeSystem, "apple.logo"),
         (.smart, s.modeAuto, "thermometer.medium"),
         (.max, s.modeMax, "wind")]
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.0) { item in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { mode = item.0 }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: item.2).font(.system(size: 11))
                        Text(item.1).font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 7)
                    .foregroundStyle(mode == item.0 ? p.onAccent : p.text2)
                    .background {
                        if mode == item.0 {
                            Capsule().fill(p.accent).matchedGeometryEffect(id: "sel", in: ns)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(mode == item.0 ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(p.control))
    }
}
