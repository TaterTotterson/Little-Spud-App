import AVFoundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

private let voiceSampleLimit = 10 * 1024 * 1024

private enum ServerPanel: String, CaseIterable, Identifiable {
    case assistant, models, voice, connections, system
    var id: String { rawValue }
    var title: String {
        switch self {
        case .assistant: return "Assistant"
        case .models: return "Models"
        case .voice: return "Voice & satellites"
        case .connections: return "Connections"
        case .system: return "System"
        }
    }
    var detail: String {
        switch self {
        case .assistant: return "Name and personality"
        case .models: return "Browse, download and switch models"
        case .voice: return "Voice sample, shared settings and devices"
        case .connections: return "See the devices paired with Tater"
        case .system: return "Shared theme, server status and storage"
        }
    }
    var icon: String {
        switch self {
        case .assistant: return "sparkles"
        case .models: return "brain"
        case .voice: return "waveform"
        case .connections: return "link"
        case .system: return "server.rack"
        }
    }
}

private struct ServerRow: Identifiable {
    var raw: [String: Any]
    var id: String { text("id").isEmpty ? text("key") : text("id") }
    func text(_ key: String) -> String { raw[key] as? String ?? "" }
    func flag(_ key: String) -> Bool { raw[key] as? Bool ?? false }
    func number(_ key: String) -> Double? { (raw[key] as? NSNumber)?.doubleValue }
    func rows(_ key: String) -> [ServerRow] { (raw[key] as? [[String: Any]] ?? []).map { ServerRow(raw: $0) } }
    func supports(_ role: String) -> Bool { (raw["roles"] as? [String] ?? []).contains(role) }
}

struct ServerSettingsDirectory: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @State private var canManage = false
    @State private var loading = false
    @State private var error = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("YOUR TATER").font(AppTheme.font(10).weight(.semibold)).tracking(1).foregroundStyle(palette.accent2)
                Spacer()
                if canManage { Text("Manage Settings").font(AppTheme.font(11)).foregroundStyle(palette.green) }
                if !model.isDemoMode {
                    Button { Task { await refresh() } } label: { Image(systemName: "arrow.clockwise") }
                        .accessibilityLabel("Refresh settings access")
                        .disabled(loading)
                }
            }
            if canManage {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PAIRED SERVER").serverEyebrow()
                    Text(model.assistantDisplayName).font(AppTheme.font(23))
                    Text("Manage your assistant from this phone.").font(AppTheme.font(12)).foregroundStyle(palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(13)
                .background(LinearGradient(colors: [palette.accent.opacity(0.19), palette.panel],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.accent.opacity(0.28), lineWidth: 1))
                VStack(spacing: 0) {
                    ForEach(ServerPanel.allCases) { panel in
                        if panel != .assistant { Divider() }
                        NavigationLink {
                            ServerSettingsPanel(panel: panel)
                        } label: {
                            HStack(spacing: 11) {
                                Image(systemName: panel.icon).frame(width: 24).foregroundStyle(palette.accent2)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(panel.title).foregroundStyle(palette.text)
                                    Text(panel.detail).font(AppTheme.font(11)).foregroundStyle(palette.muted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(AppTheme.font(11)).foregroundStyle(palette.muted)
                            }
                            .frame(minHeight: 48)
                            .padding(.horizontal, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }.background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Label(model.isDemoMode ? "Connect to your Tater" : "Server settings locked", systemImage: "lock")
                        .font(AppTheme.font(14))
                    Text(model.isDemoMode ? "Pair with a Tater to manage models, voice and satellites." :
                            "On Tater, open Settings → Connections → Spud Link and choose Allow Manage Settings for this phone.")
                        .font(AppTheme.font(12)).foregroundStyle(palette.muted)
                    if !error.isEmpty { Text(error).foregroundStyle(palette.danger).font(AppTheme.font(12)) }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(13)
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
            }
            if let hub = model.session?.hubUrl, !model.isDemoMode, let url = URL(string: hub) {
                Link(destination: url) { Label("Open Tater web settings", systemImage: "arrow.up.right") }
                    .font(AppTheme.font(12)).foregroundStyle(palette.accent2)
            }
        }
        .task { await refresh() }
    }

    private func refresh() async {
        guard !model.isDemoMode, !loading else { return }
        loading = true
        defer { loading = false }
        do {
            let result = ServerRow(raw: try await model.serverSettings())
            canManage = result.flag("can_manage")
            error = ""
        } catch {
            canManage = false
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }
}

private struct ServerSettingsPanel: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let panel: ServerPanel
    @State private var payload = ServerRow(raw: [:])
    @State private var draft: [String: String] = [:]
    @State private var error = ""
    @State private var notice = ""
    @State private var loading = true
    @State private var busy = false
    @State private var running = false
    @State private var satellite: ServerRow?
    @State private var confirmSave = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if loading { ProgressView().tint(palette.accent2) }
                if !error.isEmpty { Text(error).foregroundStyle(palette.danger) }
                if !notice.isEmpty { Text(notice).foregroundStyle(palette.green) }
                if !loading {
                    switch panel {
                    case .assistant:
                        VStack(alignment: .leading, spacing: 9) {
                            Text("Assistant name")
                            TextField("Name", text: value("name")).textFieldStyle(.roundedBorder)
                            Text("Personality / style")
                            TextEditor(text: value("personality")).frame(minHeight: 100)
                        }.serverCard()
                        saveButton("Save assistant settings")
                    case .models:
                        modelContent
                    case .voice:
                        Text("TATER’S VOICE").serverEyebrow().accessibilityAddTraits(.isHeader)
                        NavigationLink {
                            VoiceSampleSettings(ready: payload.flag("sample_ready"), name: payload.text("sample_name")) { state in
                                payload.raw["sample_ready"] = state.flag("sample_ready")
                                payload.raw["sample_name"] = state.text("sample_name")
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Label("Voice samples", systemImage: "waveform")
                                    Text(payload.flag("sample_ready") ? "In use: \(payload.text("sample_name"))" : "Add, preview or switch recordings")
                                        .font(AppTheme.font(12)).foregroundStyle(palette.muted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(palette.muted)
                            }.serverCard()
                        }.buttonStyle(.plain)
                        ServerFields(fields: payload.rows("fields"), draft: $draft)
                        if !payload.rows("fields").isEmpty { saveButton("Save shared voice settings") }
                        Text("SATELLITES").serverEyebrow()
                        if payload.rows("satellites").isEmpty { Text("No satellites are available yet.").foregroundStyle(palette.muted) }
                        ForEach(payload.rows("satellites")) { row in
                            Button { satellite = row } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(row.text("title"))
                                        Text(row.text("detail")).font(AppTheme.font(11)).foregroundStyle(palette.muted)
                                    }
                                    Spacer()
                                    Text(row.flag("online") ? "Online" : "Offline").foregroundStyle(row.flag("online") ? palette.green : palette.muted)
                                    Image(systemName: "chevron.right")
                                }.serverCard()
                            }.buttonStyle(.plain)
                        }
                    case .connections:
                        Text("This phone: \(payload.text("this_phone"))").serverCard()
                        Text("PAIRED DEVICES").serverEyebrow()
                        ForEach(payload.rows("devices")) { row in
                            LabeledContent(row.text("title"), value: row.text("detail")).serverCard()
                        }
                    case .system:
                        if error.isEmpty && model.canChangeTaterTheme {
                            ServerAppearanceSettings()
                        }
                        Text("STATUS").serverEyebrow().accessibilityAddTraits(.isHeader)
                        LabeledContent("Tater", value: payload.flag("online") ? "Online" : "Unavailable").serverCard()
                        if let bytes = payload.number("free_bytes") {
                            LabeledContent("Available storage", value: ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file))
                                .serverCard()
                        }
                    }
                }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle(panel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            Button { Task { await load() } } label: { Image(systemName: "arrow.clockwise") }
                .accessibilityLabel("Refresh \(panel.title)").disabled(loading || busy)
        }
        .task { await load() }
        .task(id: running) {
            guard running else { return }
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: 1_500_000_000)
                    let response = try await model.serverSettings(path: "/panel/model-jobs")
                    if response["running"] as? Bool == true { jobs(response) }
                    else { await load(); return }
                } catch {
                    if !Task.isCancelled { self.error = error.localizedDescription }
                    running = false
                    return
                }
            }
        }
        .sheet(item: $satellite) { row in
            NavigationStack { SatelliteServerSettings(row: row) }
                .presentationDetents([.large])
        }
        .confirmationDialog(panel == .assistant ? "Change this Tater’s assistant?" : "Apply to shared voice settings?",
                            isPresented: $confirmSave, titleVisibility: .visible) {
            Button("Save to Tater") {
                Task { await apply(["action": panel == .assistant ? "assistant" : "shared-voice", "values": draft]) }
            }
        } message: {
            Text("This changes settings on Tater, not just on this phone.")
        }
    }

    private var modelContent: some View {
        Group {
            Text("MODEL ROLES").serverEyebrow()
            if payload.rows("roles").isEmpty {
                Text("Update Tater to choose installed models by role.").foregroundStyle(palette.muted).serverCard()
            }
            ForEach(payload.rows("roles")) { role in
                NavigationLink {
                    ModelRoleSettings(
                        role: role,
                        models: payload.rows("models").filter { $0.supports(role.id) },
                        drafts: ServerRow(raw: role.id == "chat" ? (payload.raw["base_drafts"] as? [String: Any] ?? [:]) : [:]),
                        onUse: { target in Task { await apply(["action": "use", "role": role.id, "target": target]) } },
                        onUseDraft: { target, base in
                            Task { await apply(["action": "base-draft", "target": target, "values": ["base_model": base]]) }
                        }
                    )
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(role.text("title"))
                            Text(role.text("detail")).font(AppTheme.font(12)).foregroundStyle(palette.muted)
                        }
                        Spacer()
                        Text(roleSummary(role)).font(AppTheme.font(12)).foregroundStyle(palette.accent2).lineLimit(2)
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(palette.muted)
                    }.serverCard()
                }.buttonStyle(.plain).disabled(busy || running)
            }
            NavigationLink {
                ServerModelCatalog { response in jobs(response) }
            } label: { Label("Browse model catalog", systemImage: "magnifyingglass") }.serverCard()
            if running || !payload.rows("jobs").isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MODEL ACTIVITY").serverEyebrow()
                    ForEach(payload.rows("jobs")) { row in
                        Text(row.text("title")).lineLimit(2)
                        Text(row.text("status").capitalized).font(AppTheme.font(11)).foregroundStyle(palette.muted)
                        if running { ProgressView(value: min(100, max(0, row.number("progress") ?? 0)), total: 100).tint(palette.accent2) }
                    }
                }.serverCard()
            }
        }
    }

    private func value(_ key: String) -> Binding<String> {
        Binding(get: { draft[key] ?? payload.text(key) }, set: { draft[key] = $0 })
    }

    private func saveButton(_ label: String) -> some View {
        Button(label) { confirmSave = true }.buttonStyle(.borderedProminent).tint(palette.accent)
            .disabled(draft.isEmpty || busy)
    }

    private func jobs(_ response: [String: Any]) {
        payload.raw["jobs"] = response["jobs"]
        running = response["running"] as? Bool ?? false
    }

    private func load() async {
        defer { loading = false }
        if panel == .system { await model.syncTaterAppearance() }
        do {
            payload = ServerRow(raw: try await model.serverSettings(path: "/panel/\(panel.rawValue)"))
            if panel == .models { running = payload.flag("running") }
            error = ""
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }

    private func apply(_ action: [String: Any]) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        do {
            let response = try await model.serverSettings(path: "/action", action: action)
            if panel == .assistant { payload.raw.merge(draft) { _, edited in edited } }
            if panel == .voice { payload.replaceFields("fields", draft) }
            draft.removeAll()
            if panel == .models { jobs(response); await load() }
            notice = panel == .models ? "Model change requested." : "Saved to Tater."
            error = ""
        } catch { self.error = error.localizedDescription }
    }
}

private struct ServerAppearanceSettings: View {
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.taterPalette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("APPEARANCE").serverEyebrow().accessibilityAddTraits(.isHeader)
            HStack(spacing: 10) {
                Image(systemName: "paintpalette").foregroundStyle(palette.accent2)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Theme")
                    Text("Shared with all paired devices")
                        .font(AppTheme.font(11)).foregroundStyle(palette.muted)
                }
                Spacer(minLength: 8)
                if model.taterThemeSaving {
                    ProgressView().accessibilityLabel("Saving theme")
                } else {
                    Menu {
                        ForEach(TaterTheme.allCases) { theme in
                            Button { Task { await model.changeTaterTheme(theme) } } label: {
                                if theme == model.taterTheme { Label(theme.title, systemImage: "checkmark") }
                                else { Text(theme.title) }
                            }
                        }
                    } label: {
                        Label(model.taterTheme.title, systemImage: "chevron.up.chevron.down")
                            .font(AppTheme.font(12)).foregroundStyle(palette.accent2)
                    }
                    .accessibilityLabel("Theme: \(model.taterTheme.title)")
                }
            }
            .serverCard()
            if !model.taterThemeError.isEmpty {
                Text(model.taterThemeError).font(AppTheme.font(12)).foregroundStyle(palette.danger)
            }
        }
    }
}

private struct ServerModelCatalog: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    var onDownload: ([String: Any]) -> Void
    @State private var query = ""
    @State private var submittedQuery = ""
    @State private var view = "picks"
    @State private var task = "text-generation"
    @State private var models: [ServerRow] = []
    @State private var cursor = ""
    @State private var loading = false
    @State private var error = ""
    private let categories = [
        ("text-generation", "Chat"), ("image-text-to-text", "Vision"),
        ("audio-text-to-text", "Audio"), ("video-text-to-text", "Video"), ("decision", "Decision"),
    ]
    private let views = [("picks", "Tater Picks"), ("trending", "Trending"), ("downloads", "Most downloaded"), ("new", "New")]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    TextField("Search models", text: $query).textFieldStyle(.roundedBorder).submitLabel(.search)
                        .onSubmit(search)
                    Button("Search", action: search).disabled(loading)
                }
                HStack {
                    Picker("Category", selection: $task) {
                        ForEach(categories, id: \.0) { Text($0.1).tag($0.0) }
                    }
                    Spacer()
                    Picker("Sort", selection: $view) {
                        ForEach(views, id: \.0) { Text($0.1).tag($0.0) }
                    }
                }
                if loading { ProgressView() }
                if !error.isEmpty { Text(error).foregroundStyle(palette.danger) }
                if !loading && error.isEmpty && models.isEmpty { Text("No models found. Try another category or search.") }
                ForEach(models) { row in
                    NavigationLink {
                        ServerModelFiles(row: row, task: task, onDownload: onDownload)
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(row.text("title"))
                                Text(row.text("detail")).font(AppTheme.font(11)).foregroundStyle(palette.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }.serverCard()
                    }.buttonStyle(.plain)
                }
                if !cursor.isEmpty { Button("Load more") { Task { await load(more: true) } }.disabled(loading) }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle("Model catalog").navigationBarTitleDisplayMode(.inline)
        .task(id: CatalogQuery(view: view, task: task, query: submittedQuery)) { await load(more: false) }
    }

    private struct CatalogQuery: Equatable { let view: String; let task: String; let query: String }

    private func search() {
        let next = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        if view == "picks", !next.isEmpty { view = "trending" }
        if next == submittedQuery { Task { await load(more: false) } }
        submittedQuery = next
    }

    private func load(more: Bool) async {
        let requested = CatalogQuery(view: view, task: task, query: submittedQuery)
        if !more { models = []; cursor = "" }
        loading = true
        defer { if requested == CatalogQuery(view: view, task: task, query: submittedQuery) { loading = false } }
        do {
            let result = ServerRow(raw: try await model.serverSettings(path: "/catalog", query: [
                "view": requested.view, "task": requested.task, "query": requested.query, "cursor": more ? cursor : "",
            ]))
            guard !Task.isCancelled, requested == CatalogQuery(view: view, task: task, query: submittedQuery) else { return }
            let ids = Set(models.map(\.id))
            models += result.rows("models").filter { !ids.contains($0.id) }
            cursor = result.text("next_cursor")
            error = ""
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }
}

private struct ServerModelFiles: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.dismiss) private var dismiss
    let row: ServerRow
    let task: String
    let onDownload: ([String: Any]) -> Void
    @State private var files: [ServerRow] = []
    @State private var preferred = ""
    @State private var chosen: ServerRow?
    @State private var error = ""
    @State private var loading = true
    @State private var busy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(row.text("title")).font(AppTheme.font(19))
                Text("Downloads go to Tater, not this phone. They don’t change the active model.").foregroundStyle(palette.muted)
                if loading { ProgressView() }
                if !error.isEmpty { Text(error).foregroundStyle(palette.danger) }
                if !loading && files.isEmpty && error.isEmpty { Text("No compatible GGUF files found.") }
                ForEach(files) { file in
                    Button { chosen = file } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(file.text("title"))
                                Text(file.id == preferred ? "Recommended · \(file.text("detail"))" : file.text("detail"))
                                    .foregroundStyle(palette.muted).font(AppTheme.font(11))
                                if let bytes = file.number("bytes"), bytes > 0 {
                                    Text(ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file))
                                        .foregroundStyle(palette.muted).font(AppTheme.font(11))
                                }
                            }
                            Spacer()
                            Image(systemName: "arrow.down.circle")
                        }.serverCard()
                    }.buttonStyle(.plain).disabled(busy)
                }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle("Download files").navigationBarTitleDisplayMode(.inline)
        .task {
            defer { loading = false }
            do {
                let result = ServerRow(raw: try await model.serverSettings(path: "/model-files", query: ["repo": row.id]))
                files = result.rows("files")
                preferred = result.text("preferred")
            } catch { self.error = error.localizedDescription }
        }
        .confirmationDialog("Download to Tater?", isPresented: Binding(get: { chosen != nil }, set: { if !$0 { chosen = nil } }),
                            titleVisibility: .visible) {
            if let file = chosen {
                Button("Download") { Task { await download(file) } }
            }
        } message: {
            Text(chosen?.text("title") ?? "")
        }
    }

    private func download(_ file: ServerRow) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        do {
            onDownload(try await model.serverSettings(path: "/action", action: [
                "action": "download", "target": row.id, "filename": file.id, "task": task,
            ]))
            dismiss()
        } catch { self.error = error.localizedDescription }
    }
}

private func roleSummary(_ role: ServerRow) -> String {
    let model = role.text("model")
    let name = String(model.components(separatedBy: "::").first?.split(separator: "/").last ?? Substring(model))
    switch role.text("mode") {
    case "auto": return "Auto"
    case "base": return "Same as Base"
    case "api": return "API"
    case "off": return "Off"
    case "observe", "active": return [role.text("mode").capitalized, name].filter { !$0.isEmpty }.joined(separator: " · ")
    default: return name.isEmpty ? "Not set" : name
    }
}

private struct ModelRoleSettings: View {
    @Environment(\.taterPalette) private var palette
    @Environment(\.dismiss) private var dismiss
    let role: ServerRow
    let models: [ServerRow]
    let drafts: ServerRow
    let onUse: (String) -> Void
    let onUseDraft: (String, String) -> Void
    @State private var selection: ServerRow?
    @State private var draftChoice: ServerRow?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                Text(role.text("detail")).foregroundStyle(palette.muted)
                LabeledContent("Current on Tater", value: roleSummary(role)).serverCard()
                if !drafts.rows("options").isEmpty || drafts.flag("enabled") {
                    speculativeDecoding
                }
                if role.flag("automatic") && role.text("mode") != "auto" {
                    Button {
                        selection = ServerRow(raw: ["id": "auto", "title": "Automatic routing"])
                    } label: { Label("Use automatic routing", systemImage: "sparkles") }.buttonStyle(.bordered)
                }
                if role.flag("automatic") {
                    Text("Auto lets Tater choose a route that supports this media.").foregroundStyle(palette.muted)
                }
                if role.id == "decision" && role.text("mode") == "off" {
                    Text("Choosing a model starts the router in Observe mode, without taking over decisions.").foregroundStyle(palette.muted)
                }
                Text("COMPATIBLE MODELS INSTALLED ON TATER").serverEyebrow()
                if models.isEmpty { Text("No compatible local models are installed.").foregroundStyle(palette.muted) }
                else { Text("Hold to load, or tap to confirm.").foregroundStyle(palette.muted) }
                ForEach(models) { row in modelRow(row) }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle(role.text("title")).navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(selection?.text("title") ?? "Change model?",
                            isPresented: Binding(get: { selection != nil }, set: { if !$0 { selection = nil } }),
                            titleVisibility: .visible, presenting: selection) { picked in
            Button(picked.id == "auto" ? "Use Auto" : "Load for \(role.text("title"))") { use(picked.id) }
        } message: { _ in Text("This changes \(role.text("title")) on Tater, not just on this phone.") }
        .alert(draftChoice?.text("title") ?? "Change speculative decoding?",
               isPresented: Binding(get: { draftChoice != nil }, set: { if !$0 { draftChoice = nil } }), presenting: draftChoice) { choice in
            Button(choice.id.isEmpty ? "Turn off" : "Use draft") {
                onUseDraft(choice.id, drafts.text("base_model"))
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in Text("This will reload the current Base model on Tater.") }
    }

    private var speculativeDecoding: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SPECULATIVE DECODING").serverEyebrow()
            Text("Optional speed-up for the current Base model. Only matching installed drafts are shown.")
                .font(AppTheme.font(12)).foregroundStyle(palette.muted)
            if drafts.flag("enabled") && drafts.text("selected").isEmpty {
                Text(drafts.flag("embedded") ? "Using embedded MTP" : "Configured in Tater")
                    .foregroundStyle(palette.muted)
            }
            ForEach(drafts.rows("options")) { draft in
                let active = drafts.flag("enabled") && drafts.text("selected") == draft.id
                Button {
                    draftChoice = draft
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(draft.text("title"))
                            Text(draft.text("detail")).font(AppTheme.font(11)).foregroundStyle(palette.muted)
                        }
                        Spacer()
                        if active { Label("In use", systemImage: "checkmark").foregroundStyle(palette.green) }
                        else { Image(systemName: "chevron.right").foregroundStyle(palette.muted) }
                    }.contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(active)
            }
            if drafts.flag("enabled") {
                Button("Turn off speculative decoding") {
                    draftChoice = ServerRow(raw: ["title": "Turn off speculative decoding?"])
                }.buttonStyle(.bordered)
            }
        }.serverCard()
    }

    private func use(_ target: String) { onUse(target); dismiss() }

    private func modelRow(_ row: ServerRow) -> some View {
        let active = row.id == role.text("model") && !["auto", "base", "off", "api"].contains(role.text("mode"))
        return HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(row.text("title"))
                Text(row.text("detail")).font(AppTheme.font(11)).foregroundStyle(palette.muted)
            }
            Spacer()
            if active { Label("In use", systemImage: "checkmark").foregroundStyle(palette.green) }
            else { Image(systemName: "hand.tap").foregroundStyle(palette.accent2).accessibilityHidden(true) }
        }.serverCard()
            .contentShape(Rectangle()).allowsHitTesting(!active)
            .gesture(LongPressGesture(minimumDuration: 0.65).exclusively(before: TapGesture()).onEnded { result in
                guard !active else { return }
                switch result {
                case .first: use(row.id)
                case .second: selection = row
                }
            })
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(active ? [] : .isButton)
            .accessibilityAction { if !active { selection = row } }
    }
}

private struct SatelliteServerSettings: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.dismiss) private var dismiss
    let row: ServerRow
    @State private var snapshot = ServerRow(raw: [:])
    @State private var draft: [String: String] = [:]
    @State private var tab = "room_fields"
    @State private var error = ""
    @State private var notice = ""
    @State private var loading = true
    @State private var busy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label(snapshot.flag("online") ? "Online · changes apply to this satellite" : "Offline · last known settings",
                      systemImage: "dot.radiowaves.left.and.right")
                    .foregroundStyle(snapshot.flag("online") ? palette.green : palette.muted)
                if !error.isEmpty { Text(error).foregroundStyle(palette.danger) }
                if !notice.isEmpty { Text(notice).foregroundStyle(palette.green) }
                if loading { ProgressView() } else {
                    Picker("Device settings", selection: $tab) {
                        Text("Room & playback").tag("room_fields"); Text("Device settings").tag("fields")
                    }.pickerStyle(.segmented).disabled(busy)
                    let fields = snapshot.rows(tab)
                    if fields.isEmpty { Text("No additional controls are available for this device.") }
                    ServerFields(fields: fields, draft: $draft).disabled(!snapshot.flag("online") || busy)
                    Button("Save this satellite") { Task { await save() } }
                        .buttonStyle(.borderedProminent).tint(palette.accent)
                        .disabled(!snapshot.flag("online") || busy || !fields.contains { draft[$0.id] != nil })
                }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle(row.text("title")).navigationBarTitleDisplayMode(.inline)
        .toolbar { Button("Done") { dismiss() } }
        .task {
            defer { loading = false }
            do { snapshot = ServerRow(raw: try await model.serverSettings(path: "/satellite", query: ["selector": row.id])) }
            catch { self.error = error.localizedDescription }
        }
    }

    private func save() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        let section = tab
        let values = draft.filter { option in snapshot.rows(section).contains { $0.id == option.key } }
        guard !values.isEmpty else { return }
        do {
            _ = try await model.serverSettings(path: "/action", action: [
                "action": section == "room_fields" ? "satellite-room" : "satellite", "target": row.id, "values": values,
            ])
            // Keep the saved values while Tater regenerates the device snapshot.
            snapshot.replaceFields(section, values)
            for key in values.keys { draft.removeValue(forKey: key) }
            notice = "Saved to \(row.text("title"))."
            error = ""
        } catch { self.error = error.localizedDescription }
    }
}

private struct ServerFields: View {
    @Environment(\.taterPalette) private var palette
    let fields: [ServerRow]
    @Binding var draft: [String: String]
    var body: some View {
        let sections = fields.map { $0.text("section") }.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }
        ForEach(sections, id: \.self) { section in
            VStack(alignment: .leading, spacing: 12) {
                Text(section.uppercased()).serverEyebrow()
                ForEach(fields.filter { $0.text("section") == section }) { field in input(field) }
            }.serverCard()
        }
    }

    func value(_ field: ServerRow) -> Binding<String> {
        Binding(get: { draft[field.id] ?? field.text("value") }, set: { next in
            draft[field.id] = next
            if field.id == "eq_preset", next != "manual", let presets = field.raw["presets"] as? [String: String] {
                if fields.contains(where: { $0.id == "eq_bands" }) { draft["eq_bands"] = presets[next] }
                if fields.contains(where: { $0.id == "eq_loudness" }) { draft["eq_loudness"] = "false" }
            }
            if ["eq_bands", "eq_loudness"].contains(field.id), fields.contains(where: { $0.id == "eq_preset" }) {
                draft["eq_preset"] = "manual"
            }
        })
    }

    @ViewBuilder
    func input(_ field: ServerRow) -> some View {
        let binding = value(field)
        switch field.text("kind") {
        case "checkbox":
            Toggle(field.text("label"), isOn: Binding(get: { binding.wrappedValue == "true" }, set: { binding.wrappedValue = String($0) }))
                .tint(palette.accent2)
        case "select":
            Picker(field.text("label"), selection: binding) {
                let options = field.rows("options")
                if !options.contains(where: { $0.text("value") == binding.wrappedValue }) {
                    Text("Current setting").tag(binding.wrappedValue)
                }
                ForEach(options, id: \.rawOptionID) { Text($0.text("label")).tag($0.text("value")) }
            }
        case "range", "number":
            if let low = field.number("min"), let high = field.number("max"), low < high {
                VStack(alignment: .leading, spacing: 3) {
                    LabeledContent(field.text("label"), value: binding.wrappedValue)
                    Slider(value: Binding(get: { min(high, max(low, Double(binding.wrappedValue) ?? low)) },
                                          set: { binding.wrappedValue = String(format: "%.2f", $0) }),
                           in: low...high, step: max(0.01, field.number("step") ?? 1)).tint(palette.accent2)
                }
            } else { TextField(field.text("label"), text: binding).textFieldStyle(.roundedBorder).keyboardType(.numbersAndPunctuation) }
        case "equalizer":
            let labels = field.raw["bands"] as? [String] ?? []
            let bandLabels = labels.count == 8 ? labels : ["125 Hz", "250 Hz", "500 Hz", "1 kHz", "2 kHz", "3.5 kHz", "5.5 kHz", "8 kHz"]
            VStack(alignment: .leading, spacing: 5) {
                Text(field.text("label"))
                ForEach(Array(bandLabels.enumerated()), id: \.offset) { index, label in
                    HStack {
                        Text(label).frame(width: 55, alignment: .leading).font(AppTheme.font(11))
                        Slider(value: Binding(get: { bands(binding.wrappedValue)[index] }, set: {
                            var updated = bands(binding.wrappedValue)
                            updated[index] = $0
                            binding.wrappedValue = updated.map { String($0) }.joined(separator: ",")
                        }), in: -12...12, step: 0.5).tint(palette.accent2).accessibilityLabel(label)
                    }
                }
            }
        case "color":
            ColorPicker(field.text("label"), selection: Binding(get: {
                let hex = UInt32(binding.wrappedValue.dropFirst(), radix: 16) ?? 0xFF5A1F
                return Color(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
            }, set: { color in
                var red = CGFloat.zero, green = CGFloat.zero, blue = CGFloat.zero
                if UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: nil) {
                    let values = [red, green, blue].map { Int((max(0, min(1, $0)) * 255).rounded()) }
                    binding.wrappedValue = String(format: "#%02x%02x%02x", values[0], values[1], values[2])
                }
            }), supportsOpacity: false)
        default:
            VStack(alignment: .leading, spacing: 3) {
                Text(field.text("label"))
                TextField(field.text("label"), text: binding).textFieldStyle(.roundedBorder).autocorrectionDisabled()
            }
        }
    }

    private func bands(_ text: String) -> [Double] {
        let values = text.split(separator: ",").compactMap { Double($0) }
        return values.count == 8 ? values.map { min(12, max(-12, $0)) } : Array(repeating: 0, count: 8)
    }
}

private extension ServerRow {
    var rawOptionID: String { text("value") }
    mutating func replaceFields(_ section: String, _ values: [String: String]) {
        raw[section] = rows(section).map { field in
            var entry = field.raw
            if let value = values[field.id] { entry["value"] = value }
            return entry
        }
    }
}

private struct VoiceSampleSettings: View {
    private struct RecordingAction {
        let row: ServerRow
        let removesRecording: Bool
        var title: String { removesRecording ? "Delete this recording?" : "Use this saved recording?" }
        var message: String {
            let name = row.text("name")
            return removesRecording
                ? "“\(name)” will be permanently deleted from Tater. If it’s in use, you’ll need to select another recording to keep using that voice."
                : "\(name) becomes Tater’s active voice sample."
        }
    }

    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State var ready: Bool
    @State var name: String
    let onChange: (ServerRow) -> Void
    @State private var sample: (Data, String)?
    @State private var library: [ServerRow] = []
    @State private var loading = true
    @State private var recordingAction: RecordingAction?
    @State private var preview: AVAudioPlayer?
    @State private var previewID: String?
    @State private var error = ""
    @State private var importing = false
    @State private var consent = false
    @State private var uploading = false
    @State private var recorder: AVAudioRecorder?
    @State private var previousSession: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
    @State private var recordedURL: URL?
    @State private var recording = false
    @State private var visible = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("TATER’S SPEAKING VOICE").serverEyebrow()
                    Label(ready ? "Voice sample in use" : "No voice sample in use", systemImage: ready ? "checkmark.circle" : "waveform")
                        .font(AppTheme.font(17)).foregroundStyle(ready ? palette.green : palette.muted)
                    if ready && !name.isEmpty { Text(name).font(AppTheme.font(15)) }
                    Text("Tater’s voice-cloning engines use this recording as a reference for how replies should sound.")
                        .foregroundStyle(palette.muted)
                }.serverCard()
                if !error.isEmpty { Text(error).foregroundStyle(palette.danger) }
                VStack(alignment: .leading, spacing: 9) {
                    Text("ADD A RECORDING").serverEyebrow()
                    Text("Use a short, clear clip of someone speaking. Phone uploads use up to 30 seconds.").foregroundStyle(palette.muted)
                    Button { stopPreview(); importing = true } label: {
                        Label("Choose audio file", systemImage: "folder").frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                    }.buttonStyle(.bordered).disabled(uploading || recording)
                    Button {
                        if recording { stop(keep: true) } else { stopPreview(); Task { await start() } }
                    } label: {
                        Label(recording ? "Stop recording" : "Record a clip", systemImage: recording ? "stop.circle" : "mic")
                            .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                    }.buttonStyle(.bordered).tint(recording ? palette.danger : palette.accent2).disabled(uploading)
                }.serverCard()
                if let sample {
                    VStack(alignment: .leading, spacing: 9) {
                        Text("READY TO UPLOAD · NOT SAVED YET").serverEyebrow()
                        Text(sample.1)
                        Button { consent = true } label: { Label("Save and use on Tater", systemImage: "arrow.up.circle") }
                            .buttonStyle(.borderedProminent)
                            .tint(palette.accent).disabled(uploading || recording)
                        Button(role: .destructive) { self.sample = nil } label: { Label("Discard this clip", systemImage: "trash") }
                            .buttonStyle(.bordered).disabled(uploading || recording)
                    }.serverCard()
                }
                if uploading { ProgressView("Saving voice sample…") }
                Text("SAVED ON TATER").serverEyebrow()
                Text("Listen to a saved clip or switch back to it. Adding a recording keeps the previous ones.").foregroundStyle(palette.muted)
                if loading { ProgressView() }
                else if library.isEmpty { Text("No saved recordings to show.").foregroundStyle(palette.muted).serverCard() }
                ForEach(library) { recordingCard($0) }
            }.padding(16)
        }
        .background(palette.background)
        .navigationTitle("Voice samples").navigationBarTitleDisplayMode(.inline)
        .toolbar { Button { Task { await refreshLibrary() } } label: { Image(systemName: "arrow.clockwise") }
            .accessibilityLabel("Refresh saved recordings").disabled(loading || uploading) }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.audio]) { result in
            do { try choose(result.get()) } catch { self.error = error.localizedDescription }
        }
        .confirmationDialog("Use this voice on Tater?", isPresented: $consent, titleVisibility: .visible) {
            Button("I have permission · Upload") { Task { await upload() } }
        } message: {
            Text("Only use a voice you have permission to use. This clip becomes the active voice; your previous clips stay saved.")
        }
        .alert(recordingAction?.title ?? "", isPresented: showingRecordingAction, presenting: recordingAction) { action in
            Button(action.removesRecording ? "Delete recording" : "Use sample", role: action.removesRecording ? .destructive : nil) {
                Task {
                    if action.removesRecording { await removeSample(action.row) }
                    else { await selectSample(action.row) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { Text($0.message) }
        .task { await refreshLibrary() }
        .task(id: previewID) {
            guard let id = previewID else { return }
            await playPreview(id)
        }
        .task(id: recording) {
            guard recording else { return }
            do { try await Task.sleep(nanoseconds: 30_000_000_000); stop(keep: true) } catch {}
        }
        .onAppear { visible = true }
        .onDisappear { visible = false; stop(keep: false); stopPreview() }
        .onChange(of: scenePhase) { phase in if phase == .background { stop(keep: false); stopPreview() } }
    }

    private var showingRecordingAction: Binding<Bool> {
        Binding(get: { recordingAction != nil }, set: { if !$0 { recordingAction = nil } })
    }

    private func recordingCard(_ row: ServerRow) -> some View {
        let name = row.text("name")
        let isActive = row.flag("active")
        let isPreviewing = previewID == row.id
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(name)
                    if let stamp = row.number("created_at"), stamp > 0 {
                        Text(Date(timeIntervalSince1970: stamp).formatted(date: .abbreviated, time: .shortened))
                            .font(AppTheme.font(11)).foregroundStyle(palette.muted)
                    }
                }
                Spacer()
                if isActive { Text("In use").font(AppTheme.font(12)).foregroundStyle(palette.green) }
                Button { recordingAction = RecordingAction(row: row, removesRecording: true) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 15))
                        .foregroundStyle(palette.danger)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete \(name)")
                .disabled(uploading || loading || recording)
            }
            HStack {
                Button {
                    stopPreview()
                    if !isPreviewing { previewID = row.id }
                } label: {
                    Label(isPreviewing ? (preview == nil ? "Cancel preview" : "Stop") : "Play sample",
                          systemImage: isPreviewing ? "stop.fill" : "play.fill")
                }.buttonStyle(.bordered).disabled(recording)
                if !isActive {
                    Button("Use sample") { recordingAction = RecordingAction(row: row, removesRecording: false) }
                        .buttonStyle(.bordered).disabled(uploading || loading || recording)
                }
            }
        }.serverCard()
    }

    private func update(_ result: ServerRow) {
        ready = result.flag("sample_ready")
        name = result.text("sample_name")
        if result.raw["samples"] != nil { library = result.rows("samples") }
        onChange(result)
    }

    private func refreshLibrary() async {
        loading = true
        defer { loading = false }
        do { update(ServerRow(raw: try await model.serverSettings(path: "/voice-samples"))); error = "" }
        catch { if !Task.isCancelled { self.error = error.localizedDescription } }
    }

    private func selectSample(_ row: ServerRow) async {
        guard !uploading else { return }
        uploading = true
        defer { uploading = false }
        do {
            update(ServerRow(raw: try await model.serverSettings(path: "/voice-samples/\(row.id)/activate", action: [:])))
            error = ""
        } catch { self.error = error.localizedDescription }
    }

    private func removeSample(_ row: ServerRow) async {
        guard !uploading, !loading, !recording else { return }
        uploading = true
        if previewID == row.id { stopPreview() }
        defer { uploading = false }
        do {
            update(ServerRow(raw: try await model.serverSettings(path: "/voice-samples/\(row.id)/remove", action: [:])))
            error = ""
        } catch { self.error = error.localizedDescription }
    }

    private func playPreview(_ id: String) async {
        do {
            let data = try await model.serverVoicePreview(id: id)
            guard !Task.isCancelled, previewID == id, !recording else { return }
            let next = try AVAudioPlayer(data: data)
            // Keep the app's existing audio session. Only restore a playback-compatible category after recording.
            let audio = AVAudioSession.sharedInstance()
            if audio.category == .record { try audio.setCategory(.ambient) }
            guard next.play() else { throw SpudLinkAPIError.message("Could not play this recording.") }
            preview = next
            while next.isPlaying { try await Task.sleep(nanoseconds: 200_000_000) }
            if previewID == id { stopPreview() }
        } catch {
            if !Task.isCancelled, previewID == id { self.error = error.localizedDescription; stopPreview() }
        }
    }

    private func stopPreview() { preview?.stop(); preview = nil; previewID = nil }

    private func choose(_ url: URL) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let ext = url.pathExtension.lowercased()
        guard ["wav", "mp3", "flac", "m4a", "ogg", "opus", "aac"].contains(ext),
              let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0, size <= voiceSampleLimit else {
            throw SpudLinkAPIError.message("Choose a supported audio file smaller than 10 MB.")
        }
        let data = try Data(contentsOf: url)
        guard data.count <= voiceSampleLimit else { throw SpudLinkAPIError.message("Choose a file smaller than 10 MB.") }
        let stem = url.deletingPathExtension().lastPathComponent.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
        sample = (data, String(stem.prefix(70)) + "." + ext)
        error = ""
    }

    private func start() async {
        let allowed = await withCheckedContinuation { completion in
            AVAudioSession.sharedInstance().requestRecordPermission { completion.resume(returning: $0) }
        }
        guard visible, scenePhase != .background, allowed, !recording else {
            if visible && !allowed { error = "Microphone access is needed to record a voice sample." }
            return
        }
        do {
            let audio = AVAudioSession.sharedInstance()
            previousSession = (audio.category, audio.mode, audio.categoryOptions)
            try audio.setCategory(.record, mode: .default)
            try audio.setActive(true)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("m4a")
            recordedURL = url
            let next = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 24000,
                AVNumberOfChannelsKey: 1, AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ])
            guard next.record() else { throw SpudLinkAPIError.message("Recording could not start.") }
            recorder = next
            recording = true
            error = ""
        } catch { stop(keep: false); self.error = error.localizedDescription }
    }

    private func stop(keep: Bool) {
        if let url = recordedURL {
            recorder?.stop()
            if keep {
                do {
                    try choose(url)
                    if let chosen = sample { sample = (chosen.0, "voice-recording.m4a") }
                } catch { self.error = error.localizedDescription }
            }
            try? FileManager.default.removeItem(at: url)
        }
        if let (category, mode, options) = previousSession {
            let audio = AVAudioSession.sharedInstance()
            try? audio.setActive(false, options: .notifyOthersOnDeactivation)
            try? audio.setCategory(category, mode: mode, options: options)
            previousSession = nil
        }
        recordedURL = nil
        recorder = nil
        recording = false
    }

    private func upload() async {
        guard let sample, !uploading else { return }
        uploading = true
        defer { uploading = false }
        do {
            let result = ServerRow(raw: try await model.serverSettings(path: "/voice-sample", sample: sample))
            update(result)
            self.sample = nil
            error = ""
            await refreshLibrary()
        } catch { self.error = error.localizedDescription }
    }
}

private extension View {
    func serverCard() -> some View { modifier(ServerCardStyle()) }
    func serverEyebrow() -> some View { modifier(ServerEyebrowStyle()) }
}

private struct ServerCardStyle: ViewModifier {
    @Environment(\.taterPalette) private var palette
    func body(content: Content) -> some View {
        content.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            .background(palette.panel, in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(palette.line, lineWidth: 1))
    }
}

private struct ServerEyebrowStyle: ViewModifier {
    @Environment(\.taterPalette) private var palette
    func body(content: Content) -> some View {
        content.font(AppTheme.font(10).weight(.semibold)).foregroundStyle(palette.accent2)
    }
}
