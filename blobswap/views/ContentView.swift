//
//  ContentView.swift
//  blobswap
//
//  Created by ruter on 12.12.26.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @AppStorage("token") private var token = ""
    @AppStorage("app.lang") private var langRaw = "vi"

    @State private var showConfirm = false
    @State private var isRunning = false
    @State private var activationState: ActivationState = .idle
    @State private var siriGranted = false
    @State private var bundleMatches = false

    private var lang: AppLang { AppLang(rawValue: langRaw) ?? .vi }

    private let targetPaths = [
        "/private/var/mobile/Containers/Data/Application",
        "/private/var/mobile/Media",
        "/private/var/mobile/Library"
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    requirementRow(.signing)
                    requirementRow(.siri)
                    requirementRow(.icloud)
                    requirementRow(.ios)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: statusIcon)
                                .foregroundStyle(statusColor)

                            Text(statusTitle)
                                .font(.headline)

                            Spacer()
                        }

                        Button(action: activate) {
                            HStack {
                                if isRunning {
                                    ProgressView()
                                } else {
                                    Image(systemName: activationState == .active ? "checkmark.circle.fill" : "bolt.fill")
                                }

                                Text(buttonTitle)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .disabled(isRunning || activationState == .active)

                        if activationState == .active {
                            Text(lang.t("msg_success"))
                                .font(.footnote)
                                .foregroundStyle(.green)
                        } else if activationState == .failed {
                            Text(lang.t("msg_fail"))
                                .font(.footnote)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Label(lang.t("sec_activation"), systemImage: "bolt.horizontal.circle")
                } footer: {
                    Text(lang.t("note_bundle"))
                }

                Section {
                    HStack {
                        Text(token.isEmpty ? lang.t("no_token") : token)
                            .font(.system(.footnote, design: .monospaced))
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .textSelection(.enabled)

                        Spacer(minLength: 8)

                        Button {
                            UIPasteboard.general.string = token
                        } label: {
                            Image(systemName: "document.on.document")
                        }
                        .disabled(token.isEmpty)
                        .accessibilityLabel("Copy token")
                    }
                    .contextMenu {
                        Text("Class: \(tokenClass)")
                        Text("Path: \(tokenPath)")

                        Button {
                            UIPasteboard.general.string = token
                        } label: {
                            Label("Copy token", systemImage: "doc.on.doc")
                        }
                    }

                    if !token.isEmpty {
                        Button(lang.t("clear_token"), role: .destructive) {
                            showConfirm = true
                        }
                    }
                } header: {
                    Label(lang.t("sec_token"), systemImage: "lock.shield")
                }

                Section {
                    Credit(name: "roooot", role: "Main developer", profile: URL(string: "https://github.com/rooootdev")!)
                    Credit(name: "lost", role: "hotd0g", profile: URL(string: "https://github.com/lostfnm")!)
                    Credit(name: "YangJiii", role: "Logging UI & Esign guide", profile: URL(string: "https://github.com/YangJiiii")!)
                } header: {
                    Label(lang.t("sec_credits"), systemImage: "person.3")
                }
            }
            .navigationTitle("hotd0g")
            .onAppear(perform: loadProvision)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(AppLang.allCases, id: \.rawValue) { l in
                            Button(l.displayName) { langRaw = l.rawValue }
                        }
                    } label: {
                        Label(lang.displayName, systemImage: "globe")
                    }
                }
            }
            .alert(lang.t("alert_title"), isPresented: $showConfirm) {
                Button(lang.t("confirm"), role: .destructive) {
                    token = ""
                    activationState = .idle
                }
                Button(lang.t("cancel"), role: .cancel) { }
            } message: {
                Text(lang.t("alert_msg"))
            }
        }
    }

    // MARK: - Requirements

    private func requirementRow(_ req: Requirement) -> some View {
        let st = status(for: req)
        return HStack(spacing: 12) {
            Image(systemName: st.icon)
                .font(.system(size: 20))
                .foregroundStyle(st.color)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title(for: req))
                if req == .icloud, st == .bad {
                    Text(lang.t("icloud_hint"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func status(for req: Requirement) -> ReqStatus {
        switch req {
        case .signing:
            return bundleMatches ? .ok : .bad
        case .siri:
            return siriGranted ? .ok : .bad
        case .icloud:
            return iCloudAvailable ? .ok : .bad
        case .ios:
            return iosSupported ? .ok : .bad
        }
    }

    private func title(for req: Requirement) -> String {
        switch req {
        case .signing: return lang.t("req_bundle")
        case .siri: return lang.t("req_siri")
        case .icloud: return lang.t("req_icloud")
        case .ios: return lang.t("req_ios")
        }
    }

    private var iCloudAvailable: Bool {
        FileManager.default.ubiquityIdentityToken != nil
    }

    private var iosSupported: Bool {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 16
    }

    /// Reads the app's own embedded provisioning profile to verify the
    /// certificate's Siri entitlement and whether the bundle ID matches it.
    private func loadProvision() {
        guard let ent = ContentView.provisionEntitlements() else {
            siriGranted = false
            bundleMatches = false
            return
        }
        siriGranted = (ent["com.apple.developer.siri"] as? Bool) == true

        if let appID = ent["application-identifier"] as? String {
            // "TEAMID.the.bundle.id" -> "the.bundle.id"
            let profileBundle = appID.split(separator: ".").dropFirst().joined(separator: ".")
            let actual = Bundle.main.bundleIdentifier ?? ""
            bundleMatches = profileBundle == "*" || profileBundle == actual
        } else {
            bundleMatches = false
        }
    }

    private static func provisionEntitlements() -> [String: Any]? {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url) else { return nil }
        guard let start = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8)) else { return nil }
        let plistData = data.subdata(in: start.lowerBound..<end.upperBound)
        guard let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any] else { return nil }
        return plist["Entitlements"] as? [String: Any]
    }

    // MARK: - Status

    private var buttonTitle: String {
        if isRunning { return lang.t("activating") }
        return lang.t("btn_active")
    }

    private var statusTitle: String {
        switch activationState {
        case .idle: return lang.t("status_idle")
        case .checking: return lang.t("activating")
        case .active: return lang.t("status_active")
        case .failed: return lang.t("status_failed")
        }
    }

    private var statusIcon: String {
        switch activationState {
        case .idle: return "bolt.circle"
        case .checking: return "arrow.triangle.2.circlepath"
        case .active: return "checkmark.shield.fill"
        case .failed: return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch activationState {
        case .idle, .checking: return .secondary
        case .active: return .green
        case .failed: return .orange
        }
    }

    private var tokenClass: String {
        token.split(separator: ";").first { $0.contains("com.apple") }.map(String.init) ?? "N/A"
    }

    private var tokenPath: String {
        token.split(separator: ";").last.map(String.init) ?? "N/A"
    }

    private func activate() {
        guard !isRunning else { return }

        isRunning = true
        activationState = .checking

        DispatchQueue.global(qos: .userInitiated).async {
            for path in targetPaths {
                _ = path.withCString { bs_grant($0) }
            }

            let issuedToken = getToken(for: targetPaths[0])
            let consumed = issuedToken.map(consumeToken) ?? false

            DispatchQueue.main.async {
                if let issuedToken, consumed {
                    token = issuedToken
                    activationState = .active
                } else {
                    activationState = .failed
                }
                isRunning = false
            }
        }
    }

    private func consumeToken(_ token: String) -> Bool {
        token.withCString { sandbox_extension_consume($0) >= 0 }
    }

    private func getToken(for path: String) -> String? {
        guard let result = "com.apple.app-sandbox.read-write".withCString({
            sandbox_extension_issue_file($0, path, 0)
        }) else {
            return nil
        }

        defer { free(result) }
        return String(cString: result)
    }
}

private enum Requirement {
    case signing, siri, icloud, ios
}

private enum ReqStatus {
    case unknown, ok, bad

    var icon: String {
        switch self {
        case .unknown: return "circle"
        case .ok: return "checkmark.circle.fill"
        case .bad: return "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .unknown: return .secondary
        case .ok: return .green
        case .bad: return .orange
        }
    }
}

private enum ActivationState {
    case idle
    case checking
    case active
    case failed
}

struct Credit: View {
    let name: String
    let role: String
    let profile: URL

    private var pfp: URL? {
        URL(string: profile.absoluteString + ".png")
    }

    var body: some View {
        Link(destination: profile) {
            HStack(alignment: .top) {
                AsyncImage(url: pfp) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())

                VStack(alignment: .leading) {
                    Text(name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(role)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
        }
        .buttonStyle(.plain)
    }
}
