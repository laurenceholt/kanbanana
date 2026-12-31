import KanbananaCore
import KanbananaServices
import AppKit
import SwiftUI
import XCTest
@testable import AgentKanban

final class FocusTests: XCTestCase {
    private func card(_ id: String, state: Column = .ready, updated: Double = 100) -> Conversation {
        Conversation(id: id, provider: "codex", nativeID: id, title: id, folder: "", updated: updated,
                     requests: [.init(id: "request", text: "Build it", time: updated)], state: state,
                     reason: "", response: "", eventID: "event", eventTime: updated, url: "")
    }

    @MainActor func testFocusIncludesAllProjectsAndIgnoresHiddenFilters() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        let first = Project(name: "First"), second = Project(name: "Second")
        try await store.installFixture { state in state.projects = [first, second] }
        try await store.installFixture { state in state.cards = [card("older"), card("newer", updated: 200), card("parked"), card("running", state: .running)] }
        var a = Disposition(); a.projectID = first.id
        var b = Disposition(); b.projectID = second.id
        var parked = a; parked.parked = true
        try await store.installFixture { state in state.dispositions = ["older": a, "newer": b, "parked": parked] }
        store.selectedProject = first.id; store.search = "no matches"; store.parking = true
        XCTAssertTrue(store.visible.isEmpty)
        XCTAssertEqual(store.focusCards(in: .ready).map(\.id), ["newer", "older"])
        XCTAssertEqual(store.focusCards(in: .running).map(\.id), ["running"])
        XCTAssertEqual(store.focusCards(in: .ready).count, store.count(.ready))
    }

    @MainActor func testFocusTracksManualMovesAndNewRequests() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        var c = card("work")
        store.apply(.init(cards: [c], health: ["codex": "Connected"], scannedAt: 100))
        store.mark(c, .dealtWith)
        XCTAssertTrue(store.focusCards(in: .ready).isEmpty)
        XCTAssertEqual(store.focusCards(in: .dealtWith).map(\.id), [c.id])
        store.mark(c, .todo)
        XCTAssertEqual(store.focusCards(in: .todo).map(\.id), [c.id])
        c.requests.append(.init(id: "next", text: "Another round", time: 201))
        c.state = .running; c.updated = 201; c.eventTime = 201; c.eventID = "started"
        store.apply(.init(cards: [c], health: ["codex": "Connected"], scannedAt: 201))
        XCTAssertTrue(store.focusCards(in: .todo).isEmpty)
        XCTAssertEqual(store.focusCards(in: .running).map(\.id), [c.id])
        c.state = .ready; c.updated = 202; c.eventTime = 202; c.eventID = "delivered"
        store.apply(.init(cards: [c], health: ["codex": "Connected"], scannedAt: 202))
        XCTAssertEqual(store.focusCards(in: .ready).map(\.id), [c.id])
    }

    @MainActor func testCardRemindersStayIndependentAcrossColumnsAndReload() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        let c = card("one"), other = card("two")
        store.apply(.init(cards: [c, other], health: ["codex": "Connected"], scannedAt: 100))
        store.setTodoNote(c.id, "Next round")
        let first = CardReminder(text: "Call Alex")
        let second = CardReminder(text: "Check preview on iPad")
        store.saveReminder(c.id, first)
        store.saveReminder(c.id, second)
        store.saveReminder(c.id, CardReminder(text: " \n "))
        XCTAssertEqual(store.disposition(c).reminders, [first, second])
        XCTAssertEqual(store.column(c), .ready)
        XCTAssertNil(store.disposition(other).reminders)
        XCTAssertNil(store.todoNoteCard)
        store.search = "ipad"
        XCTAssertEqual(store.visible.map(\.id), [c.id])

        store.mark(c, .dealtWith)
        var edited = first
        edited.text = "  Call tomorrow  "
        store.saveReminder(c.id, edited)
        store.completeReminder(c.id, second.id)
        XCTAssertEqual(store.column(c), .dealtWith)
        XCTAssertTrue(store.visible.isEmpty)
        await store.persist()
        let loaded = await BoardStore.loaded(root: root, start: false)
        edited.text = "Call tomorrow"
        XCTAssertEqual(loaded.disposition(c).reminders, [edited])
        XCTAssertEqual(loaded.focusCards(in: .dealtWith).map(\.id), [c.id])
        var next = c
        next.state = .running
        next.requests.append(.init(id: "new", text: "Try again", time: 200))
        next.eventTime = 200
        next.eventID = "start"
        next.updated = 200
        loaded.apply(.init(cards: [next], health: ["codex": "Connected"], scannedAt: 200))
        XCTAssertEqual(loaded.column(next), .running)
        XCTAssertEqual(loaded.disposition(next).reminders, [edited])
        loaded.completeReminder(next.id, first.id)
        XCTAssertNil(loaded.disposition(next).reminders)
        XCTAssertEqual(loaded.column(next), .running)
        XCTAssertEqual(loaded.disposition(next).todoNote, "Next round")
        await loaded.persist()
        let reopened = await BoardStore.loaded(root: root, start: false)
        XCTAssertNil(reopened.disposition(next).reminders)
    }

    @MainActor func testRealCardsGrowForEachReminderEvenWhenCollapsed() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = await BoardStore.loaded(root: root, start: false)
        let c = card("Preview")
        let one = CardReminder(text: "Check on iPad")
        let two = CardReminder(text: "Ask Alex")
        for column in Column.board + [.unknown] {
            for compact in [false, true] {
                func height(_ notes: [CardReminder]?) -> CGFloat {
                    var d = Disposition()
                    d.reminders = notes
                    let view = ConversationCard(store: store, card: c, project: nil, projects: [],
                        disposition: d, displayedColumn: column, latestSummary: nil,
                        compact: compact, showHistory: {}).frame(width: compact ? 180 : 240)
                    return NSHostingView(rootView: view).fittingSize.height
                }
                let plain = height(nil), single = height([one])
                XCTAssertGreaterThan(single, plain, "\(column), compact \(compact)")
                XCTAssertGreaterThan(height([one, two]), single, "\(column), compact \(compact)")
            }
        }
    }

    func testOpenRemindersPreventOnlyAutomaticParking() {
        let c = card("example")
        var state = SavedState()
        state.cards = [c]
        let reminder = CardReminder(text: "Read draft")
        state.apply(.saveReminder(c.id, reminder), now: 100)
        let later = 100.0 + 9 * 86400
        let active = Lifecycle.reconcile(c, c, state.dispositions[c.id]!, now: later, healthy: true)
        XCTAssertFalse(active.parked)
        state.apply(.park(c.id, true), now: later)
        XCTAssertEqual(state.dispositions[c.id]?.parked, true)
        XCTAssertEqual(state.dispositions[c.id]?.reminders, [reminder])
        state.apply(.park(c.id, false), now: later)
        state.apply(.completeReminder(c.id, reminder.id), now: later)
        XCTAssertTrue(Lifecycle.reconcile(c, c, state.dispositions[c.id]!, now: later + 8 * 86400, healthy: true).parked)
    }

    func testNarrowFrameFitsShortAndSecondaryDisplaysWithoutChangingFullBoardKey() {
        let secondary = NSRect(x: -1440, y: -100, width: 1440, height: 800)
        let previous = NSRect(x: -1400, y: 80, width: 1000, height: 600)
        let focus = BoardLayout.focus.initialFrame(beside: previous, on: secondary)
        XCTAssertEqual(focus.size, NSSize(width: 300, height: 740))
        XCTAssertEqual(focus.maxX, previous.maxX)
        XCTAssertTrue(secondary.contains(focus))
        let small = NSRect(x: 0, y: 0, width: 1024, height: 650)
        XCTAssertTrue(small.contains(BoardLayout.focus.fitting(focus, on: small)))
        XCTAssertEqual(BoardLayout.columns.frameName, "AgentKanbanBoard")
        XCTAssertEqual(BoardLayout.projects.frameName, BoardLayout.columns.frameName)
        XCTAssertNotEqual(BoardLayout.focus.frameName, BoardLayout.columns.frameName)
    }
}
