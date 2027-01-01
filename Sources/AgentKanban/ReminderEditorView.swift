import KanbananaCore
import SwiftUI

/// Keep the draft on the board so a status update can move the card during entry.
struct ReminderEditor: Identifiable {
    let cardID: String
    let title: String
    let reminder: CardReminder?
    var id: String { cardID }

    init(card: Conversation, reminder: CardReminder? = nil) {
        cardID = card.id
        title = card.title
        self.reminder = reminder
    }
}

struct ReminderEditorView: View {
    @Environment(\.boardAppearance) private var appearance
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool
    let store: BoardStore
    let editor: ReminderEditor
    @State private var draft: CardReminder

    init(store: BoardStore, editor: ReminderEditor) {
        self.store = store
        self.editor = editor
        _draft = State(initialValue: editor.reminder ?? CardReminder(text: ""))
    }

    private var empty: Bool { draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(editor.title).font(appearance.font(12, weight: .semibold)).lineLimit(2)
            TextField("Remind me to…", text: $draft.text)
                .textFieldStyle(.roundedBorder).focused($focused)
                .accessibilityLabel("Reminder").onSubmit(save)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button(editor.reminder == nil ? "Add" : "Save", action: save)
                    .keyboardShortcut(.defaultAction).disabled(empty)
            }
        }
        .padding(14).frame(width: 272)
        .onAppear { focused = true }
    }

    private func save() {
        guard !empty else { return }
        store.saveReminder(editor.cardID, draft)
        dismiss()
    }
}

/// Use the same card and actions in both lists while keeping its status visible.
struct ReminderListCard<Content: View>: View {
    let store: BoardStore
    let card: Conversation
    @ViewBuilder let content: () -> Content
    @Environment(\.boardAppearance) private var appearance

    var body: some View {
        let status = store.column(card)
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: status.symbol)
                Text(status.title)
                if store.disposition(card).parked { Text("· Parked") }
            }.font(appearance.font(10, weight: .semibold)).foregroundStyle(appearance.ink)
                .frame(height: 14).padding(.leading, 6)
            content()
        }
    }
}
