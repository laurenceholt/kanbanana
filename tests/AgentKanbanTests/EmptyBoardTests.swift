import KanbananaCore
import KanbananaServices
import XCTest
@testable import AgentKanban

final class EmptyBoardTests: XCTestCase {
    @MainActor func testFirstInstallDistinguishesScanningEmptyDisabledAndUnreadable() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false, credentials: DemoCredentials())
        store.scanning = true
        XCTAssertEqual(store.emptyBoardState(focusColumn: .ready), .scanning)
        store.scanning = false
        XCTAssertEqual(store.emptyBoardState(focusColumn: .ready), .noLocalConversations)
        store.apply(ProviderSnapshot(provider: .codex, cards: [], health: ProviderHealth(.accessDenied), inventoryComplete: false, knownIDs: [], scannedAt: 100, completeHistory: false))
        XCTAssertEqual(store.emptyBoardState(), .connectionProblem)
        try await store.installFixture { state in
            var privacy = PrivacyOptions(); privacy.disabledProviders = Set(ProviderID.allCases.map(\.rawValue)); state.privacy = privacy
        }
        XCTAssertEqual(store.emptyBoardState(), .monitoringOff)
        await store.stop()
    }

    @MainActor func testMissingChatGPTSignalIsExplainedAsACatalogLimitation() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false, credentials: DemoCredentials())
        let card = Conversation(id: "chatgpt:example", provider: "chatgpt", nativeID: "example", title: "Example",
            folder: "", updated: 100, requests: [], state: .unknown, reason: "No completion signal", eventID: "catalog:100", eventTime: 100, url: "")
        store.apply(ProviderSnapshot(provider: .chatgpt, cards: [card], health: ProviderHealth(.connected),
            inventoryComplete: false, knownIDs: [card.id], scannedAt: 101))
        XCTAssertTrue(store.statusCheckMessage?.contains("ChatGPT has not exposed status") == true)
        XCTAssertFalse(store.statusCheckMessage?.contains("retrying automatically") == true)
        await store.stop()
    }

    @MainActor func testEmptyStatusIsNotMistakenForAnEmptyInstallation() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var fixture = DemoData.state()
        fixture.cards = fixture.cards.filter { $0.state == .running }
        let store = await BoardStore.loaded(root: root, start: false, initialState: fixture, credentials: DemoCredentials())
        XCTAssertEqual(store.emptyBoardState(focusColumn: .ready), .columnEmpty(.ready))
        store.search = "no matches"; store.selectedProject = "hidden-filter"; store.parking = true
        XCTAssertEqual(store.emptyBoardState(), .filtered)
        XCTAssertEqual(store.emptyBoardState(focusColumn: .ready), .columnEmpty(.ready))
        store.selectProject(nil)
        XCTAssertEqual(store.emptyBoardState(), .parkingEmpty)
        await store.stop()
    }

    @MainActor func testAllParkedOffersRecoveryInsteadOfStartingNewWork() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var fixture = DemoData.state()
        for card in fixture.cards { fixture.dispositions[card.id, default: Disposition()].parked = true }
        let store = await BoardStore.loaded(root: root, start: false, initialState: fixture, credentials: DemoCredentials())
        XCTAssertEqual(store.emptyBoardState(), .allParked)
        XCTAssertEqual(store.emptyBoardState(focusColumn: .ready), .allParked)
        store.parking = true
        XCTAssertFalse(store.visible.isEmpty)
        await store.stop()
    }

    @MainActor func testFirstDeltaIsKeptAndDisabledSourcesCannotBlockStartup() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let card = try XCTUnwrap(DemoData.state().cards.first { $0.provider == "codex" })
        let reader = ImmediateMonitor(card: card)
        var state = SavedState()
        state.onboardingComplete = true
        let store = BoardStore(root: root, initialState: state, monitor: reader, credentials: DemoCredentials())
        await store.ready()
        XCTAssertNil(store.readerError)
        XCTAssertEqual(store.cards.map(\.id), [card.id])
        XCTAssertEqual(store.waitingForProviders, [.codex])
        XCTAssertTrue(store.scanning)
        XCTAssertEqual(store.scanLabel, "Checking Codex…")
        XCTAssertEqual(store.integrationStatus(.opencode), "Off")
        XCTAssertEqual(store.integrationStatus(.claude), "No local sessions")
        reader.finish()
        XCTAssertFalse(store.scanning)
        XCTAssertEqual(store.integrationStatus(.codex), "1 local conversation")
        store.retryStatus()
        XCTAssertTrue(store.scanning)
        reader.finish()
        XCTAssertFalse(store.scanning)
        XCTAssertEqual(store.cards.count, 1)
        await store.stop()
    }

    @MainActor func testOnboardingWithNoEnabledSourcesDoesNotWaitForReplies() async {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = BoardStore(root: root, monitor: ImmediateMonitor(card: nil), credentials: DemoCredentials())
        await store.ready()
        XCTAssertTrue(store.needsOnboarding)
        for provider in store.enabledProviders { store.setProvider(provider.rawValue, enabled: false) }
        store.completeOnboarding()
        XCTAssertFalse(store.scanning)
        XCTAssertEqual(store.emptyBoardState(), .monitoringOff)
        await store.stop()
    }
}

/// Replies inside start(), before the store can finish its first Keychain check.
@MainActor private final class ImmediateMonitor: SessionMonitoring {
    let card: Conversation?
    var reply: (@MainActor @Sendable (ProviderSnapshot) -> Void)?
    init(card: Conversation?) { self.card = card }
    func start(_ configuration: ReaderConfiguration, receive: @escaping @MainActor @Sendable (ProviderSnapshot) -> Void) {
        guard let card else { return }
        reply = receive
        receive(ProviderSnapshot(provider: .claude, cards: [], health: ProviderHealth(.noSessions),
            inventoryComplete: false, knownIDs: [], scannedAt: 100, completeHistory: false))
        receive(ProviderSnapshot(provider: .codex, cards: [card], health: ProviderHealth(.connected),
            inventoryComplete: false, knownIDs: [], scannedAt: 101, completeHistory: false))
    }
    func finish() {
        guard let card else { return }
        reply?(ProviderSnapshot(provider: .codex, cards: [], health: ProviderHealth(.connected),
            inventoryComplete: true, knownIDs: [card.id], scannedAt: 102, completeHistory: false))
    }
    func stop() async { reply = nil }
    func history(_ card: Conversation, before: String?) async throws -> HistoryPage { throw ReaderFailure.missing }
}
