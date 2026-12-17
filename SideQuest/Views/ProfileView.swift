import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var game: GameStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle().stroke(Color.orange.opacity(0.2), lineWidth: 12)
                            Circle().trim(from: 0, to: game.levelProgress)
                                .stroke(Color.orange, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            VStack {
                                Text("\(game.level)").font(.system(size: 44, weight: .heavy, design: .rounded))
                                Text("LEVEL").font(.caption.bold()).foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 140, height: 140)
                        Text(game.rankTitle).font(.title2.bold())
                        Text("\(game.xp) XP total · \(game.xpToNext) to next level")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                }

                Section("Stats") {
                    StatRow(label: "Quests completed", value: "\(game.journal.count)", icon: "checkmark.seal")
                    StatRow(label: "Current streak", value: "\(game.currentStreak) days", icon: "flame")
                    StatRow(label: "Best streak", value: "\(game.bestStreak) days", icon: "trophy")
                    StatRow(label: "Photos logged", value: "\(game.journal.filter { $0.photoFile != nil }.count)", icon: "camera")
                }

                Section("Vibes") {
                    ForEach(Vibe.allCases) { v in
                        HStack {
                            Label(v.title, systemImage: v.icon).foregroundStyle(v.color)
                            Spacer()
                            Text("\(game.count(for: v))").bold()
                        }
                    }
                }

                Section("Badges") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 16) {
                        ForEach(game.badges) { b in
                            VStack(spacing: 6) {
                                Image(systemName: b.icon)
                                    .font(.title)
                                    .frame(width: 56, height: 56)
                                    .background(b.earned ? Color.orange.opacity(0.2) : Color.gray.opacity(0.12), in: Circle())
                                    .foregroundStyle(b.earned ? Color.orange : Color.gray)
                                Text(b.name).font(.caption.bold()).multilineTextAlignment(.center)
                                Text(b.detail).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            }
                            .opacity(b.earned ? 1 : 0.6)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
            Spacer()
            Text(value).bold()
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var game: GameStore
    @EnvironmentObject var store: StoreManager
    @State private var versionTaps = 0
    @State private var confirmReset = false

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        List {
            Section("Purchases") {
                Button("Restore purchases") { Task { await store.restore() } }
            }
            Section {
                Button("Reset all progress", role: .destructive) { confirmReset = true }
            }
            #if SIDELOAD_BUILD
            if store.devUnlocked {
                Section("Tester") {
                    Toggle("Tester unlock (all packs)", isOn: $store.devUnlocked)
                }
            }
            #endif
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(version).foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    #if SIDELOAD_BUILD
                    versionTaps += 1
                    if versionTaps >= 7 {
                        store.devUnlocked = true
                        versionTaps = 0
                    }
                    #endif
                }
            } footer: {
                Text("SideQuest: one small real-world adventure a day. Be safe, respect people and places, and skip any quest that doesn't feel right.")
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Erase your journal, photos and XP?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset everything", role: .destructive) { game.resetAll() }
        }
    }
}
