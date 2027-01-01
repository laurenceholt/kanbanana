import KanbananaCore
import KanbananaServices
import XCTest
@testable import AgentKanban

final class TodoTests: XCTestCase {
    private let now = 1_800_000_000.0
    private func card() -> Conversation {
        Conversation(id: "codex:todo", provider: "codex", nativeID: "todo", title: "Build installer", folder: "/example", updated: now, requests: [.init(id: "request-1", text: "Build it", time: now - 30)], state: .ready, reason: "", response: "", eventID: "delivered", eventTime: now, url: "codex://threads/todo")
    }

    @MainActor func testChecklistIsOneCardPerConversationAcrossEveryStatus() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        var state = SavedState()
        for column in Column.board + [.unknown] {
            var c = card()
            c.id = column.rawValue
            c.state = column == .dealtWith ? .ready : column
            state.cards.append(c)
            if column == .dealtWith { state.apply(.mark(c.id, .dealtWith), now: now) }
        }
        try await store.installFixture { $0 = state }
        XCTAssertFalse(Column.board.contains(.todo))
        XCTAssertEqual(Column.views.first, .todo)
        let first = CardReminder(text: "Proofread")
        let second = CardReminder(text: "Check layout")
        for c in store.cards {
            let original = store.column(c)
            store.saveReminder(c.id, first)
            store.saveReminder(c.id, second)
            XCTAssertEqual(store.column(c), original)
            XCTAssertEqual(store.count(original), 1)
        }
        store.boardList = .reminders
        XCTAssertEqual(store.count(.todo), store.cards.count)
        XCTAssertEqual(store.visible, store.focusCards(in: .todo))
        let c = try XCTUnwrap(store.cards.first { $0.state == .running })
        store.togglePriority(c.id)
        XCTAssertEqual(store.visible.first?.id, c.id)
        store.park(c, true)
        XCTAssertEqual(store.focusCards(in: .todo).first?.id, c.id)
        store.completeReminder(c.id, first.id)
        XCTAssertEqual(store.count(.todo), 5)
        store.completeReminder(c.id, second.id)
        XCTAssertEqual(store.count(.todo), 4)
        XCTAssertTrue(store.disposition(c).parked)
        XCTAssertEqual(store.column(c), .running)
        XCTAssertEqual(store.visible, store.focusCards(in: .todo))
        store.search = "Proofread"
        XCTAssertEqual(store.visible.count, 4)
        store.search = "No match"
        XCTAssertTrue(store.visible.isEmpty)
        XCTAssertEqual(store.focusCards(in: .todo).count, 4)
        await store.stop()
    }

    @MainActor func testReviewedCardStaysInChecklistUntilLastReminderIsChecked() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        let c = card()
        store.apply(.init(cards: [c], health: ["codex": "Connected"], scannedAt: now))
        let task = CardReminder(text: "Review")
        store.saveReminder(c.id, task)
        XCTAssertEqual(store.count(.ready), 1)
        store.mark(c, .dealtWith)
        XCTAssertEqual(store.count(.ready), 0)
        XCTAssertEqual(store.count(.todo), 1)
        store.completeReminder(c.id, task.id)
        XCTAssertEqual(store.count(.todo), 0)
        XCTAssertEqual(store.count(.dealtWith), 1)
        XCTAssertEqual(store.emptyBoardState(focusColumn: .todo), .columnEmpty(.todo))
        let current = store.saved
        store.mark(c, .todo)
        XCTAssertFalse(store.moveToLane(c, projectID: store.saved.projects.first?.id, column: .todo))
        XCTAssertEqual(current, store.saved)
        await store.stop()
    }

    func testLegacyConversionIsIdempotentAndPreservesOtherCuration() {
        let c = card()
        var state = SavedState()
        state.cards = [c]
        var old = Disposition(projectID: "p", assignmentLocked: true, manualColumn: .todo,
                             manualRevision: c.revision, todoRequestID: "request-1", todoNote: "  Call Alex  ", priority: true)
        let existing = CardReminder(text: "Keep this")
        old.reminders = [existing]
        state.dispositions[c.id] = old
        state.dispositions["blank"] = Disposition(manualColumn: .todo, todoNote: " \n")
        state.dispositions["parked"] = Disposition(parked: true, todoNote: "Saved after moving")
        old.todoNote = existing.text
        state.dispositions["same"] = old
        XCTAssertTrue(state.migrateTodoNotes())
        let migrated = state.dispositions[c.id]!
        XCTAssertEqual(migrated.reminders?.map(\.text), ["Keep this", "Call Alex"])
        XCTAssertEqual(migrated.reminders?.first, existing)
        XCTAssertEqual(migrated.projectID, "p")
        XCTAssertEqual(migrated.priority, true)
        XCTAssertNil(migrated.manualColumn)
        XCTAssertNil(migrated.manualRevision)
        XCTAssertNil(migrated.todoRequestID)
        XCTAssertNil(migrated.todoNote)
        XCTAssertEqual(Lifecycle.column(c, migrated), .ready)
        XCTAssertEqual(state.dispositions["blank"]?.reminders?.first?.text, "Follow up")
        XCTAssertEqual(state.dispositions["parked"]?.reminders?.first?.text, "Saved after moving")
        XCTAssertEqual(state.dispositions["parked"]?.parked, true)
        XCTAssertEqual(state.dispositions["same"]?.reminders, [existing])
        let before = state
        XCTAssertFalse(state.migrateTodoNotes())
        XCTAssertEqual(state, before)
    }

    func testOlderDispositionsDecodeWithoutSynthesizingWork() throws {
        let old = Data(#"{"assignmentLocked":false,"parked":false,"parkedManually":false,"restoredAt":0}"#.utf8)
        let decoded = try JSONDecoder().decode(Disposition.self, from: old)
        XCTAssertFalse(decoded.hasReminders)
        var c = card(); c.state = .todo
        XCTAssertEqual(Lifecycle.column(c, decoded), .unknown)
    }
}
