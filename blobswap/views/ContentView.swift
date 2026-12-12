//
//  ContentView.swift
//  blobswap
//
//  Created by ruter on 12.12.26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("token") var token = ""
    @AppStorage("hide_token") var hide_token = false

    @State private var path = "/private/var/mobile/Containers/"
    @State private var show_confirm = false
    @State private var logText = ""
    @State private var isRunning = false

    var valid: Bool {
        (sandbox_extension_consume(token)) >= 0
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("path", text: $path)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                } header: {
                    Label("Target", systemImage: "mappin.and.ellipse")
                }

                Section {
                    HStack {
                        if hide_token {
                            if token != "Failed to get token." {
                                SecureField("Token", text: .constant(token))
                                    .disabled(true)
                            } else {
                                Text(token)
                            }
                        } else {
                            Text(token.isEmpty ? "No token set." : token)
                        }

                        Spacer()

                        Button {
                            UIPasteboard.general.string = token
                        } label: {
                            Image(systemName: "document.on.document")
                        }
                    }
                    .contextMenu {
                        Text("Class: \(token.split(separator: ";").first { $0.contains("com.apple") }.map(String.init) ?? "N/A")")
                        Text("Path: \(token.split(separator: ";").last.map(String.init) ?? "N/A")")

                        Button {
                            UIPasteboard.general.string = token
                        } label: {
                            Label("Copy token", systemImage: "doc.on.doc")
                        }
                    }
                    .lineLimit(1)

                    if !valid {
                        Button {
                            isRunning = true
                            logText = ""
                            bs_clear_log()

                            DispatchQueue.global(qos: .userInitiated).async {
                                path.withCString { bs_grant($0) }
                                let t = get_token(path)
                                let log = String(cString: bs_get_log())
                                DispatchQueue.main.async {
                                    token = t ?? "Failed to get token."
                                    logText = log
                                    isRunning = false
                                }
                            }
                        } label: {
                            if isRunning {
                                ProgressView()
                            } else {
                                Text(token.isEmpty ? "Get token" : token == "Failed to get token." ? "Retry" : "Get new token")
                            }
                        }
                        .disabled(isRunning)
                    } else {
                        Button {
                            show_confirm = true
                        } label: {
                            Text("Clear token")
                        }
                        .foregroundColor(.red)
                    }
                } header: {
                    Label("Token", systemImage: "lock.shield")
                } footer: {
                    if !valid && !token.isEmpty && token != "Failed to get token." {
                        Text("Your sandbox token is invalid.")
                    }
                }

                if !logText.isEmpty {
                    Section {
                        Text(logText)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)

                        Button {
                            UIPasteboard.general.string = logText
                        } label: {
                            Label("Copy log", systemImage: "doc.on.doc")
                        }
                    } header: {
                        Label("Log", systemImage: "terminal")
                    }
                }

                Section {
                    Credit(name: "roooot", role: "Main developer", profile: URL(string: "https://github.com/rooootdev")!)
                    Credit(name: "lost", role: "hotd0g", profile: URL(string: "https://github.com/lostfnm")!)
                    Credit(name: "YangJiii", role: "Logging UI & Esign guide", profile: URL(string: "https://github.com/YangJiiii")!)
                } header: {
                    Label("Credits", systemImage: "person.3")
                }
            }
            .navigationTitle("blob_swap")
            .alert("Are you sure?", isPresented: $show_confirm) {
                Button("Confirm", role: .destructive) {
                    token = ""
                }
            } message: {
                Text("Confirm that you want to clear your sandbox token")
            }
        }
    }
    
    func get_token(_ path: String) -> String? {
        print("(bs) issuing token for: \(path)")

        guard let result = "com.apple.app-sandbox.read-write".withCString({
            sandbox_extension_issue_file($0, path, 0)
        }) else {
            print("(bs) failed to issue token")
            return nil
        }

        defer { free(result) }

        let token = String(cString: result)
        print("(bs) token issued successfully")

        return token
    }
}

struct Credit: View {
    let name: String
    let role: String
    let profile: URL

    private var pfp: URL? {
        URL(string: profile.absoluteString + ".png")
    }

    var body: some View {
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

                Text(role)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .onTapGesture {
            UIApplication.shared.open(profile)
        }
    }
}
