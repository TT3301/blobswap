import SwiftUI

struct OnboardingView: View {
    @AppStorage("app.lang") private var langRaw = "vi"
    @AppStorage("token") private var token = ""

    @State private var isRunning = false
    @State private var result: ActivationResult = .idle

    var onComplete: () -> Void

    private var lang: AppLang { AppLang(rawValue: langRaw) ?? .vi }

    private let targetPaths = [
        "/private/var/mobile/Containers/Data/Application",
        "/private/var/mobile/Media",
        "/private/var/mobile/Library",
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                langPickerRow
                headerSection
                requirementsCard
                if result == .success {
                    resultBanner(text: lang.t("onboard.success"), color: .green, icon: "checkmark.shield.fill")
                } else if result == .failed {
                    resultBanner(text: lang.t("onboard.fail"), color: .orange, icon: "exclamationmark.triangle.fill")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
    }

    // MARK: - Language picker

    private var langPickerRow: some View {
        HStack {
            Spacer()
            Menu {
                ForEach(AppLang.allCases, id: \.rawValue) { l in
                    Button(l.displayName) { langRaw = l.rawValue }
                }
            } label: {
                Label(lang.displayName, systemImage: "globe")
                    .font(.subheadline.weight(.medium))
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)

            Text(lang.t("onboard.title"))
                .font(.title.bold())
            Text(lang.t("onboard.subtitle"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }

    // MARK: - Requirements card

    private var requirementsCard: some View {
        VStack(spacing: 0) {
            sectionHeader(lang.t("onboard.req_header"))

            reqRow(
                symbol: "signature",
                title: lang.t("onboard.req_bundle"),
                badge: nil
            )
            Divider().padding(.leading, 48)

            reqRow(
                symbol: "mic.badge.plus",
                title: lang.t("onboard.req_siri"),
                badge: nil
            )
            Divider().padding(.leading, 48)

            reqRow(
                symbol: "iphone",
                title: lang.t("onboard.req_ios"),
                badge: iosVersionBadge
            )

            if result == .idle || result == .failed {
                Divider().padding(.leading, 48)
                noteRow(lang.t("onboard.note_bundle"))
            }
        }
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }

    private var iosVersionBadge: (String, Color) {
        let ver = ProcessInfo.processInfo.operatingSystemVersion
        let supported = ver.majorVersion >= 17
        return supported
            ? (lang.t("onboard.ios_ok"), .green)
            : (lang.t("onboard.ios_bad"), .red)
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    private func reqRow(symbol: String, title: String, badge: (String, Color)?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.tint)
                .frame(width: 28)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let (label, color) = badge {
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func noteRow(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
    }

    // MARK: - Result banner

    private func resultBanner(text: String, color: Color, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            color.opacity(0.1),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        VStack(spacing: 8) {
            if result == .success {
                Button {
                    onComplete()
                } label: {
                    Text(lang.t("onboard.btn_continue"))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            } else {
                Button(action: runActivation) {
                    HStack(spacing: 8) {
                        if isRunning {
                            ProgressView().controlSize(.small).tint(.white)
                        } else {
                            Image(systemName: "bolt.fill")
                        }
                        Text(isRunning ? lang.t("onboard.activating") : lang.t("onboard.btn_active"))
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isRunning)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    // MARK: - Activation

    private func runActivation() {
        guard !isRunning else { return }
        isRunning = true
        result = .idle

        DispatchQueue.global(qos: .userInitiated).async {
            for path in targetPaths {
                _ = path.withCString { bs_grant($0) }
            }

            let issued = getToken(for: targetPaths[0])
            let consumed = issued.map { tok in
                tok.withCString { sandbox_extension_consume($0) >= 0 }
            } ?? false

            DispatchQueue.main.async {
                if let tok = issued, consumed {
                    token = tok
                    result = .success
                } else {
                    result = .failed
                }
                isRunning = false
            }
        }
    }

    private func getToken(for path: String) -> String? {
        guard let raw = "com.apple.app-sandbox.read-write".withCString({
            sandbox_extension_issue_file($0, path, 0)
        }) else { return nil }
        defer { free(raw) }
        return String(cString: raw)
    }
}

private enum ActivationResult: Equatable {
    case idle, success, failed
}
