import KanbananaCore
import SwiftUI
import UniformTypeIdentifiers

enum SettingsSection: String, CaseIterable, Identifiable {
    case integrations = "Integrations", summaries = "Summaries", data = "Data"
    var id: Self { self }
}

struct SettingsView: View {
    @ObservedObject var store: BoardStore
    @Environment(\.dismiss) private var dismiss
    @State private var key = ""
    @State private var model: String
    @State private var section: SettingsSection
    private let closeWindow: (() -> Void)?

    init(store: BoardStore, section: SettingsSection = .integrations, closeWindow: (() -> Void)? = nil) {
        self.store = store
        self.closeWindow = closeWindow
        _section = State(initialValue: section)
        _model = State(initialValue: store.saved.model)
    }

    private func close() {
        if let closeWindow { closeWindow() } else { dismiss() }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Settings", selection: $section) {
                ForEach(SettingsSection.allCases) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented).labelsHidden()
            ScrollView {
                Group {
                    switch section {
                    case .integrations: integrationSettings
                    case .summaries: summarySettings
                    case .data: DataControls(store: store)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(3)
            }.id(section).disabled(store.isLoading)
            Divider()
            HStack {
                Button("Quit kanbanana") { NSApplication.shared.terminate(nil) }
                Spacer()
                Button("Done", action: close).keyboardShortcut(.cancelAction)
            }
        }.textFieldStyle(.roundedBorder).padding(22).frame(width: 540, height: 510)
            .background(Color(nsColor: .windowBackgroundColor))
            .onDisappear { key = "" }
    }

    private var integrationSettings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Conversations on this Mac").font(.title2.bold())
            Text("kanbanana looks back 14 days and keeps watching for new activity. It only sees local history on this Mac. No API key needed.")
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                if store.scanning { ProgressView().controlSize(.small) }
                Text(store.scanning ? store.scanLabel : store.monitoringLabel).font(.callout.weight(.medium))
                Spacer()
                Button("Check again") { store.retryStatus() }
                    .disabled(store.scanning || store.enabledProviders.isEmpty)
            }
            IntegrationOptions(store: store)
            Text("OpenCode 2 includes requests and replies. Your summary settings apply. Check OpenCode for approval requests.").font(.caption).foregroundStyle(.secondary)
            Text("Experimental ChatGPT monitoring reads titles and limited status from the desktop catalog. Keep the source app open for updates. Chats open in your browser. No messages or summaries.").font(.caption).foregroundStyle(.secondary)
            Button("Find older conversations") { store.startReader(days: 3650); close() }
                .disabled(store.enabledProviders.isEmpty || store.scanning)
        }
    }

    private var summarySettings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("OpenAI summaries").font(.headline)
            Text("Optional: turn long excerpts into short reminders. Your board works without a key; summaries don't discover conversations or connect another Mac.").font(.callout)
            DisclosureGroup("See what a summary changes") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Fictional example").font(.caption).foregroundStyle(.secondary)
                    Text("Local excerpt: I've finished updating the forecast card. I added keyboard controls, fixed the drag targets, and ran the interaction tests…")
                    Text("AI summary: Fixed drag targets and keyboard controls; interaction tests pass.").fontWeight(.medium)
                }.font(.caption).padding(.vertical, 6)
            }
            Text("1 · Create an OpenAI API key").font(.subheadline.bold())
            HStack {
                Link("Open API keys ↗", destination: HelpLinks.apiKeys)
                Link("API billing ↗", destination: HelpLinks.billing)
                Link("Step-by-step guide ↗", destination: HelpLinks.topic("optional-ai-summaries"))
            }.font(.caption)
            Text("API usage is billed separately from ChatGPT. Sign in to OpenAI, set up API billing if needed, then create a secret key. Never put it in a chat or public issue.").font(.caption).foregroundStyle(.secondary)
            Text("2 · Save the key on this Mac").font(.subheadline.bold())
            Label(store.credentialStatus.message, systemImage: store.credentialStatus == .saved ? "checkmark.shield" : "key")
                .font(.callout.weight(.semibold))
            HStack {
                SecureField(store.credentialStatus == .saved ? "Paste a replacement key" : "OpenAI API key", text: $key).disabled(store.savingKey)
                Button(store.savingKey ? "Saving…" : store.credentialStatus == .saved ? "Replace key" : "Save key") {
                    Task { if await store.saveKey(key) { key = "" } }
                }.disabled(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || store.savingKey)
            }
            Text("The saved key stays hidden. Leave this field empty to keep using it.").font(.caption).foregroundStyle(.secondary)
            Text("3 · Choose whether to enable summaries").font(.subheadline.bold())
            Text("When enabled, selected request text and the latest agent report go directly to OpenAI. Project goals and card reminders stay on your Mac. Your key is stored in macOS Keychain. Saving it does not turn summaries on.").font(.caption).foregroundStyle(.secondary)
            Toggle("Enable summaries", isOn: Binding(get: { store.saved.aiEnabled }, set: { store.setAIEnabled($0) }))
                .disabled(store.savingKey || (!store.saved.aiEnabled && store.credentialStatus != .saved))
            if !store.saved.aiEnabled { Text("Summaries are off. Local excerpts still work.").font(.caption).foregroundStyle(.secondary) }
            HStack {
                Text("Model").font(.caption)
                TextField("GPT model", text: $model).onSubmit { store.setModel(model) }
                Button("Apply") { store.setModel(model) }.disabled(model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || model == store.saved.model)
            }
            Button("Delete saved key", role: .destructive) { Task { await store.deleteKey() } }.disabled(store.credentialStatus == .missing || store.savingKey)
            HStack(alignment: .top) {
                Text(store.aiStatus).font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                Button("Retry summaries") { store.retrySummaries() }.disabled(store.savingKey || store.isSummarizing)
            }
            Stepper("Daily summary limit: \(store.privacy.dailySummaryLimit)", value: Binding(get: { store.privacy.dailySummaryLimit }, set: { store.setDailyLimit($0) }), in: 1...1000, step: 10)
            Text("\(store.summaryAttemptsToday) attempts today. Each attempt can make up to two API calls. This is a request limit, not a dollar budget; prices depend on your model and request size.").font(.caption).foregroundStyle(.secondary)
            DisclosureGroup("Exclude projects from cloud summaries") {
                ForEach(store.saved.projects) { project in
                    Toggle(project.name, isOn: Binding(get: { store.privacy.excludedSummaryProjects.contains(project.id) }, set: { store.setSummaryExcluded(project.id, excluded: $0) }))
                }
                Text("Checked projects stay local. Existing cached summaries remain visible. Requests already sent cannot be recalled.").font(.caption)
            }
            Link("Privacy and OpenAI data handling", destination: URL(string: "https://github.com/laurenceholt/kanbanana/blob/main/PRIVACY.md")!)
        }.task { model = store.saved.model; await store.refreshKeyStatus() }
    }
}
