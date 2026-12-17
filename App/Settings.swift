import SwiftUI
import AppKit
import Combine

final class SettingsWindow {
    static let shared = SettingsWindow()
    private var window: NSWindow?
    private var titleSub: AnyCancellable?

    func show(model: FanModel) {
        if window == nil {
            titleSub = model.$language.sink { [weak self] lang in self?.window?.title = lang.strings.settings }
            let host = NSHostingController(rootView: SettingsView().environmentObject(model))
            host.sizingOptions = .preferredContentSize
            let w = NSWindow(contentViewController: host)
            w.styleMask = [.titled, .closable, .fullSizeContentView]
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.isMovableByWindowBackground = true
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        window?.title = model.strings.settings
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

struct SettingsView: View {
    @EnvironmentObject var model: FanModel
    @ObservedObject private var updater = Updater.shared

    private let p = Palette.ember
    private var s: Strings { model.strings }
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 12) {
                if let icon = NSApp.applicationIconImage {
                    Image(nsImage: icon).resizable().frame(width: 40, height: 40)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(s.settings).font(.system(size: 20, weight: .bold))
                    Text("FanControl · \(s.version) \(version)").font(.system(size: 11)).foregroundStyle(p.text3)
                }
            }

            section(s.appearance) {
                Card {
                    sliderRow(s.transparency, value: model.transparency, range: 0...0.5) { model.transparency = $0 }
                    if #available(macOS 26, *) {
                        divider
                        sliderRow("Liquid Glass", value: model.liquidGlass, range: 0...1) { model.liquidGlass = $0 }
                    }
                }
            }

            section(s.helper) {
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Circle().fill(model.helperRunning ? p.accent : p.text3).frame(width: 7, height: 7)
                            Text(model.helperRunning ? s.helperActive : s.notInstalled).font(.system(size: 13, weight: .medium))
                            Spacer()
                            Button(model.busy ? s.working : (model.helperRunning ? s.remove : s.install)) {
                                model.helperRunning ? model.uninstallHelper() : model.installHelper()
                            }
                            .buttonStyle(AccentButtonStyle(filled: !model.helperRunning))
                            .disabled(model.busy)
                            .help(model.helperRunning ? s.removeHelp : "")
                        }
                        Text(s.helperNeeded).font(.system(size: 11)).foregroundStyle(p.text3)
                            .fixedSize(horizontal: false, vertical: true)
                        if let err = model.helperError {
                            Text(err).font(.system(size: 11)).foregroundStyle(p.danger)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(16)
                }
            }

            section(s.updates) {
                Card {
                    HStack {
                        Text(updateStatus).font(.system(size: 13, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Button(updateAction) {
                            updater.available == nil ? updater.check() : updater.install()
                        }
                        .buttonStyle(AccentButtonStyle(filled: updater.available != nil))
                        .disabled(updater.state == .checking || updater.state == .installing)
                    }
                    .padding(16)
                }
            }

            section(s.language) {
                Card {
                    ForEach(Array(AppLanguage.allCases.enumerated()), id: \.element) { index, lang in
                        if index > 0 { divider }
                        Button { model.language = lang } label: {
                            HStack {
                                Text(lang.nativeName).font(.system(size: 13, weight: .medium))
                                Spacer()
                                if model.language == lang {
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(p.accent)
                                }
                            }
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 40)
        .padding(.bottom, 24)
        .frame(width: 440, alignment: .leading)
        .foregroundStyle(p.text)
        .background(p.background.ignoresSafeArea())
        .environment(\.strings, s)
        .environment(\.liquidGlass, model.liquidGlass)
        .preferredColorScheme(.dark)
    }

    private var updateStatus: String {
        switch updater.state {
        case .checking: return s.checking
        case .installing: return s.updating
        case .checkFailed: return s.checkFailed
        case .installFailed: return s.installFailed
        case .upToDate: return s.upToDate
        case .idle: return updater.available.map { s.updateAvailable($0.version) } ?? s.updates
        }
    }

    private var updateAction: String {
        updater.available.map { s.updateTo($0.version) } ?? s.check
    }

    private var divider: some View { Rectangle().fill(p.cardStroke).frame(height: 1).padding(.horizontal, 16) }

    private func sliderRow(_ title: String, value: Double, range: ClosedRange<Double>,
                           onChange: @escaping (Double) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 13, weight: .medium))
            HStack(spacing: 10) {
                LevelSlider(title: title, value: value, range: range, step: 0.01, onChange: onChange)
                Text("\(Int((value * 100).rounded()))%")
                    .font(p.number(12)).monospacedDigit().foregroundStyle(p.text2)
                    .frame(width: 40, alignment: .trailing)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: title).padding(.leading, 16)
            content()
        }
    }
}
