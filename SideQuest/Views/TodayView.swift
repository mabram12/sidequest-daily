import SwiftUI

struct TodayView: View {
    @EnvironmentObject var game: GameStore
    @EnvironmentObject var store: StoreManager
    @State private var showComplete = false
    @State private var celebration: Int?
    @State private var showOnboarding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    vibePicker
                    if game.completedToday {
                        doneCard
                    } else if let quest = game.todayQuest {
                        QuestCard(quest: quest)
                        actions(for: quest)
                    } else {
                        ContentUnavailableView("No quest found", systemImage: "questionmark.circle", description: Text("Try another vibe."))
                    }
                }
                .padding()
            }
            .background(LinearGradient(colors: [Color.orange.opacity(0.15), Color(.systemBackground)], startPoint: .top, endPoint: .center).ignoresSafeArea())
            .navigationTitle("Today's Quest")
            .sheet(isPresented: $showComplete) {
                if let quest = game.todayQuest {
                    CompleteQuestSheet(quest: quest) { earned in
                        celebration = earned
                    }
                }
            }
            .overlay {
                if let earned = celebration {
                    CelebrationView(xp: earned, level: game.level, rank: game.rankTitle) {
                        withAnimation { celebration = nil }
                    }
                    .transition(.opacity)
                }
            }
            .fullScreenCover(isPresented: $showOnboarding) {
                OnboardingView { vibe in
                    game.setVibe(vibe, unlockedPacks: store.unlockedPackIDs)
                    game.finishOnboarding()
                    showOnboarding = false
                }
            }
            .onAppear {
                game.refreshIfNeeded(unlockedPacks: store.unlockedPackIDs)
                if !game.onboarded { showOnboarding = true }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Level \(game.level) · \(game.rankTitle)")
                    .font(.headline)
                ProgressView(value: game.levelProgress)
                    .tint(.orange)
                Text("\(game.xpToNext) XP to level \(game.level + 1)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack {
                Image(systemName: "flame.fill").font(.title).foregroundStyle(game.currentStreak > 0 ? Color.orange : Color.gray)
                Text("\(game.currentStreak)").font(.headline)
            }
            .accessibilityLabel("Streak \(game.currentStreak) days")
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var vibePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's vibe").font(.subheadline.bold()).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    VibeChip(title: "Surprise me", icon: "dice", color: .gray, selected: game.vibe == nil) {
                        game.setVibe(nil, unlockedPacks: store.unlockedPackIDs)
                    }
                    ForEach(Vibe.allCases) { v in
                        VibeChip(title: v.title, icon: v.icon, color: v.color, selected: game.vibe == v) {
                            game.setVibe(v, unlockedPacks: store.unlockedPackIDs)
                        }
                    }
                }
            }
            .disabled(game.accepted || game.completedToday)
            .opacity(game.accepted || game.completedToday ? 0.5 : 1)
        }
    }

    @ViewBuilder
    private func actions(for quest: Quest) -> some View {
        VStack(spacing: 12) {
            if game.accepted {
                Button {
                    showComplete = true
                } label: {
                    Label("I did it! Log proof", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(.green)
            } else {
                Button {
                    withAnimation { game.accept() }
                } label: {
                    Label("Accept quest", systemImage: "checkmark.seal")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            let left = game.rerollsLeft(premium: store.isPremium)
            Button {
                withAnimation { game.reroll(unlockedPacks: store.unlockedPackIDs, premium: store.isPremium) }
            } label: {
                Label("Reroll (\(left) left today)", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(left == 0)
            if !store.isPremium {
                Text("Unlock quest packs for 3 rerolls a day and 40+ new quests.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var doneCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 60)).foregroundStyle(.green)
            Text("Quest complete!").font(.title2.bold())
            if let entry = game.journal.first {
                Text(entry.title).font(.headline)
                Text("+\(entry.xp) XP").foregroundStyle(.orange).bold()
            }
            Text("A new quest unlocks tomorrow. Come back to keep your streak going.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct VibeChip: View {
    let title: String
    let icon: String
    let color: Color
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(selected ? color : color.opacity(0.15), in: Capsule())
                .foregroundStyle(selected ? Color.white : color)
        }
        .buttonStyle(.plain)
    }
}

struct QuestCard: View {
    let quest: Quest

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(quest.vibe.title, systemImage: quest.vibe.icon)
                    .font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Color.white.opacity(0.25), in: Capsule())
                Spacer()
                Text(quest.difficulty.label).font(.caption.bold())
                Text("· \(quest.xp) XP").font(.caption.bold())
            }
            Text(quest.title)
                .font(.system(.title, design: .rounded).bold())
            Text(quest.detail)
                .font(.body)
            if let pack = QuestCatalog.pack(quest.packID), !pack.isFree {
                Label(pack.name, systemImage: pack.icon)
                    .font(.caption)
                    .opacity(0.85)
            }
        }
        .foregroundStyle(.white)
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [quest.vibe.color, quest.vibe.color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: quest.vibe.color.opacity(0.35), radius: 12, y: 6)
    }
}

struct CelebrationView: View {
    let xp: Int
    let level: Int
    let rank: String
    let dismiss: () -> Void
    @State private var pop = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea().onTapGesture(perform: dismiss)
            VStack(spacing: 14) {
                Text("🎉").font(.system(size: 80)).scaleEffect(pop ? 1 : 0.3)
                Text("+\(xp) XP").font(.system(size: 44, weight: .heavy, design: .rounded)).foregroundStyle(.orange)
                Text("Level \(level) · \(rank)").font(.headline)
                Button("Nice", action: dismiss).buttonStyle(.borderedProminent)
            }
            .padding(32)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
            .padding(40)
        }
        .onAppear { withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) { pop = true } }
    }
}

struct OnboardingView: View {
    let done: (Vibe?) -> Void
    @State private var choice: Vibe?

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "flag.checkered.2.crossed").font(.system(size: 70)).foregroundStyle(.orange)
            Text("SideQuest").font(.system(size: 40, weight: .heavy, design: .rounded))
            Text("Every day, one small real-world adventure. Do it, snap proof, earn XP and build your quest journal.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Text("What's your vibe?").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
                ForEach(Vibe.allCases) { v in
                    VibeChip(title: v.title, icon: v.icon, color: v.color, selected: choice == v) { choice = v }
                }
            }
            .padding(.horizontal)
            Spacer()
            Button {
                done(choice)
            } label: {
                Text(choice == nil ? "Surprise me" : "Start my first quest")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
        }
    }
}
