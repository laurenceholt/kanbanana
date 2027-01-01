import KanbananaCore
import KanbananaServices
import AppKit
import SwiftUI

@main struct RenderPreview {
    @MainActor static func main() async throws {
        _ = NSApplication.shared
        let resources = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Resources")
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("agent-kanban-render-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: root) }
        let preferences = UserDefaults(suiteName: root.lastPathComponent)!
        defer { preferences.removePersistentDomain(forName: root.lastPathComponent) }
        if let layout = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_LAYOUT"] { preferences.set(layout, forKey: "boardLayout") }
        if let background = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_BACKGROUND"] { preferences.set(background, forKey: BoardBackground.preferenceKey) }
        if let cards = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_CARDS"] { preferences.set(cards, forKey: CardPaper.preferenceKey) }
        if let theme = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_THEME"] { preferences.set(theme, forKey: BoardTheme.preferenceKey) }
        let mode = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_MODE"] ?? "board"
        var state = DemoData.state(mode: mode, priority: ProcessInfo.processInfo.environment["KANBAN_PREVIEW_PRIORITY"] == "1")
        if mode.hasPrefix("empty") { state.cards = []; state.projects = []; state.dispositions = [:] }
        let store = await BoardStore.loaded(root: root, start: false, initialState: state, credentials: DemoCredentials())
        DemoData.showHealth(in: store)
        await store.refreshKeyStatus()
        if mode.hasPrefix("empty") {
            for provider in ProviderID.allCases {
                store.apply(ProviderSnapshot(provider: provider, cards: [], health: ProviderHealth(.noSessions), inventoryComplete: true, knownIDs: [], scannedAt: Date().timeIntervalSince1970, completeHistory: false))
            }
        }
        store.parking = mode == "parking"
        if mode == "reminders" { store.boardList = .reminders }
        let boats = state.projects.dropFirst().first ?? Project(name: "Example")
        if CommandLine.arguments.count > 2 { store.search = CommandLine.arguments[2] }
        if let artID = ProcessInfo.processInfo.environment["KANBAN_PREVIEW_ART"], let index = ArtBackdrop.artworks.firstIndex(where: { $0.id == artID }) {
            preferences.set(ArtBackdrop.offset(selecting: index, at: .now, context: state.projects.map(\.name).joined(separator: " ")), forKey: "photoOffset")
        }
        let content: AnyView
        switch mode {
        case "welcome": content = AnyView(WelcomeView(store: store))
        case "settings": content = AnyView(SettingsView(store: store))
        case "summaries": content = AnyView(SettingsView(store: store, section: .summaries))
        case "artlibrary": content = AnyView(ArtLibraryView(artOffset: .constant(0), context: ""))
        case "artcrops":
            content = AnyView(VStack(alignment: .leading, spacing: 12) {
                Text("kanbanana / art, up close").font(.system(size: 24, weight: .medium, design: .serif))
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                    ForEach(ArtBackdrop.artworks) { artwork in
                        VStack(alignment: .leading, spacing: 5) {
                            ArtDetail(artwork: artwork, thumbnail: true).frame(height: 300)
                            Text(artwork.title).font(.system(size: 10)).lineLimit(1)
                        }
                    }
                }
            }.padding(20).foregroundStyle(.white).background(Color.black))
        case "icons": content = AnyView(ProjectIconLibrary(store: store, project: boats, done: {}).padding(24).background(BoardStyle.canvas))
        case "projects": content = AnyView(ProjectsView(store: store))
        case "stacks": content = AnyView(BoardView(store: store, initiallyStacked: true, layoutPreferences: preferences))
        case "focus", "emptyfocus":
            preferences.set(BoardLayout.focus.rawValue, forKey: "boardLayout")
            content = AnyView(BoardView(store: store, layoutPreferences: preferences))
        case "lanes", "outage":
            preferences.set(BoardLayout.projects.rawValue, forKey: "boardLayout")
            content = AnyView(BoardView(store: store, layoutPreferences: preferences))
        default: content = AnyView(BoardView(store: store, layoutPreferences: preferences))
        }
        let view = content.environment(\.artResourceRoot, resources).environment(\.colorScheme, BoardAppearance.saved(in: preferences).scheme).environment(\.boardAppearance, BoardAppearance.saved(in: preferences))
        let host = NSHostingView(rootView: view)
        let boardMode = ["board", "stacks", "lanes", "outage", "parking", "reminders", "emptyboard"].contains(mode)
        let width = Double(ProcessInfo.processInfo.environment["KANBAN_PREVIEW_WIDTH"] ?? (["focus", "emptyfocus"].contains(mode) ? "300" : boardMode ? "840" : ["settings", "summaries"].contains(mode) ? "540" : "500")) ?? 840
        host.frame = NSRect(x: 0, y: 0, width: width, height: mode == "artcrops" ? Double((ArtBackdrop.artworks.count + 5) / 6 * 325 + 80) : mode == "artlibrary" ? 570 : ["focus", "emptyfocus"].contains(mode) ? 740 : ["settings", "summaries"].contains(mode) ? 510 : mode == "welcome" ? 540 : boardMode ? 574 : 450)
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
        host.cacheDisplay(in: host.bounds, to: rep)
        let target = URL(fileURLWithPath: CommandLine.arguments[1])
        try rep.representation(using: .png, properties: [:])?.write(to: target)
        await store.stop()
        print("Available icons: \(ProjectSymbol.availableIndices.count)/\(ProjectSymbol.palette.count). Colors: \(ProjectColor.palette.count).")
        for index in ProjectSymbol.palette.indices where !ProjectSymbol.availableIndices.contains(index) { print("Unavailable symbol: \(ProjectSymbol.palette[index].systemName)") }
    }
}
