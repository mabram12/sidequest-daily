import SwiftUI

struct JournalView: View {
    @EnvironmentObject var game: GameStore

    var body: some View {
        NavigationStack {
            Group {
                if game.journal.isEmpty {
                    ContentUnavailableView("Your journal is empty", systemImage: "book.closed", description: Text("Complete today's quest to write your first page."))
                } else {
                    List {
                        ForEach(game.journal) { entry in
                            NavigationLink(value: entry) {
                                JournalRow(entry: entry, photo: game.photo(for: entry))
                            }
                        }
                        .onDelete { idx in
                            for i in idx { game.delete(game.journal[i]) }
                        }
                    }
                }
            }
            .navigationTitle("Quest Journal")
            .navigationDestination(for: JournalEntry.self) { entry in
                JournalDetailView(entry: entry)
            }
        }
    }
}

struct JournalRow: View {
    let entry: JournalEntry
    let photo: UIImage?

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(entry.vibe.color.opacity(0.2))
                if let photo {
                    Image(uiImage: photo).resizable().scaledToFill()
                } else {
                    Image(systemName: entry.vibe.icon).foregroundStyle(entry.vibe.color)
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.title).font(.headline).lineLimit(2)
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text("+\(entry.xp)").font(.subheadline.bold()).foregroundStyle(.orange)
        }
    }
}

struct JournalDetailView: View {
    let entry: JournalEntry
    @EnvironmentObject var game: GameStore
    @State private var note = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let photo = game.photo(for: entry) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                Label(entry.vibe.title, systemImage: entry.vibe.icon)
                    .foregroundStyle(entry.vibe.color).font(.subheadline.bold())
                Text(entry.title).font(.title2.bold())
                Text(entry.date.formatted(date: .complete, time: .shortened)).foregroundStyle(.secondary)
                Text("+\(entry.xp) XP").foregroundStyle(.orange).bold()
                if let quest = QuestCatalog.all.first(where: { $0.id == entry.questID }) {
                    Text(quest.detail).foregroundStyle(.secondary)
                }
                Text("Notes").font(.headline)
                TextField("Add a note", text: $note, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...10)
                    .onSubmit { game.updateNote(entry, note: note) }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { note = entry.note }
        .onDisappear { if note != entry.note { game.updateNote(entry, note: note) } }
    }
}
