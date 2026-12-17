import Foundation
import SwiftUI
import UIKit

/// Small deterministic RNG so the "quest of the day" is stable for a given day.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

struct SaveState: Codable {
    var xp: Int = 0
    var journal: [JournalEntry] = []
    var vibe: Vibe? = nil
    var dayKey: String = ""
    var questID: String? = nil
    var accepted: Bool = false
    var rerollsUsed: Int = 0
    var onboarded: Bool = false
}

@MainActor
final class GameStore: ObservableObject {
    @Published private(set) var state = SaveState()

    private let saveURL: URL
    private let photoDir: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        saveURL = docs.appendingPathComponent("sidequest.json")
        photoDir = docs.appendingPathComponent("photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: photoDir, withIntermediateDirectories: true)
        if let data = try? Data(contentsOf: saveURL),
           let decoded = try? JSONDecoder().decode(SaveState.self, from: data) {
            state = decoded
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: saveURL, options: .atomic)
        }
    }

    // MARK: Day handling

    static func dayKey(_ date: Date = Date()) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    var todayQuest: Quest? {
        guard let id = state.questID else { return nil }
        return QuestCatalog.all.first { $0.id == id }
    }

    var completedToday: Bool {
        let key = Self.dayKey()
        return state.journal.contains { Self.dayKey($0.date) == key }
    }

    var vibe: Vibe? { state.vibe }
    var accepted: Bool { state.accepted }
    var onboarded: Bool { state.onboarded }

    func finishOnboarding() {
        state.onboarded = true
        save()
    }

    func rerollsAllowed(premium: Bool) -> Int { premium ? 3 : 1 }
    func rerollsLeft(premium: Bool) -> Int { max(0, rerollsAllowed(premium: premium) - state.rerollsUsed) }

    /// Picks a quest for today if the day rolled over or nothing is picked yet.
    func refreshIfNeeded(unlockedPacks: Set<String>) {
        let key = Self.dayKey()
        if state.dayKey != key {
            state.dayKey = key
            state.rerollsUsed = 0
            state.accepted = false
            state.questID = pick(unlockedPacks: unlockedPacks, salt: 0)?.id
            save()
        } else if state.questID == nil {
            state.questID = pick(unlockedPacks: unlockedPacks, salt: 0)?.id
            save()
        }
    }

    func setVibe(_ vibe: Vibe?, unlockedPacks: Set<String>) {
        state.vibe = vibe
        if !completedToday && !state.accepted {
            state.questID = pick(unlockedPacks: unlockedPacks, salt: state.rerollsUsed)?.id
        }
        save()
    }

    func reroll(unlockedPacks: Set<String>, premium: Bool) {
        guard rerollsLeft(premium: premium) > 0, !completedToday else { return }
        state.rerollsUsed += 1
        state.accepted = false
        let previous = state.questID
        var next = pick(unlockedPacks: unlockedPacks, salt: state.rerollsUsed)
        var attempt = 0
        while next?.id == previous && attempt < 5 {
            attempt += 1
            next = pick(unlockedPacks: unlockedPacks, salt: state.rerollsUsed * 31 + attempt)
        }
        state.questID = next?.id
        save()
    }

    func accept() {
        state.accepted = true
        save()
    }

    private func pick(unlockedPacks: Set<String>, salt: Int) -> Quest? {
        let slot = TimeSlot.current()
        let recentCutoff = Calendar.current.date(byAdding: .day, value: -21, to: Date()) ?? Date()
        let recent = Set(state.journal.filter { $0.date > recentCutoff }.map { $0.questID })
        let available = QuestCatalog.all.filter { unlockedPacks.contains($0.packID) }

        let tiers: [[Quest]] = [
            available.filter { ($0.vibe == state.vibe || state.vibe == nil) && $0.fits(slot) && !recent.contains($0.id) },
            available.filter { ($0.vibe == state.vibe || state.vibe == nil) && !recent.contains($0.id) },
            available.filter { $0.fits(slot) && !recent.contains($0.id) },
            available,
        ]
        guard let pool = tiers.first(where: { !$0.isEmpty }) else { return nil }

        var seed: UInt64 = 1469598103934665603
        for byte in "\(Self.dayKey())|\(state.vibe?.rawValue ?? "any")|\(salt)".utf8 {
            seed = (seed ^ UInt64(byte)) &* 1099511628211
        }
        var rng = SeededRNG(seed: seed)
        // Prefer quests from premium packs a little so purchases feel worth it.
        let weighted = pool.flatMap { $0.packID == "starter" ? [$0] : [$0, $0] }
        return weighted.randomElement(using: &rng)
    }

    // MARK: Completion

    @discardableResult
    func complete(quest: Quest, photo: UIImage?, note: String) -> Int {
        var file: String? = nil
        if let photo, let data = photo.jpegData(compressionQuality: 0.8) {
            let name = UUID().uuidString + ".jpg"
            if (try? data.write(to: photoDir.appendingPathComponent(name), options: .atomic)) != nil {
                file = name
            }
        }
        let streakBonus = min(currentStreak, 7) * 5
        let photoBonus = file == nil ? 0 : 15
        let earned = quest.xp + streakBonus + photoBonus
        let entry = JournalEntry(questID: quest.id, title: quest.title, vibe: quest.vibe, xp: earned, date: Date(), note: note, photoFile: file)
        state.journal.insert(entry, at: 0)
        state.xp += earned
        state.accepted = false
        save()
        return earned
    }

    func delete(_ entry: JournalEntry) {
        if let file = entry.photoFile {
            try? FileManager.default.removeItem(at: photoDir.appendingPathComponent(file))
        }
        state.journal.removeAll { $0.id == entry.id }
        state.xp = max(0, state.xp - entry.xp)
        save()
    }

    func updateNote(_ entry: JournalEntry, note: String) {
        guard let i = state.journal.firstIndex(where: { $0.id == entry.id }) else { return }
        state.journal[i].note = note
        save()
    }

    func photo(for entry: JournalEntry) -> UIImage? {
        guard let file = entry.photoFile else { return nil }
        return UIImage(contentsOfFile: photoDir.appendingPathComponent(file).path)
    }

    var journal: [JournalEntry] { state.journal }

    // MARK: Progress

    var xp: Int { state.xp }

    static func xpNeeded(forLevel level: Int) -> Int { 50 * (level - 1) * level }

    var level: Int {
        var l = 1
        while state.xp >= Self.xpNeeded(forLevel: l + 1) { l += 1 }
        return l
    }

    var levelProgress: Double {
        let lo = Self.xpNeeded(forLevel: level)
        let hi = Self.xpNeeded(forLevel: level + 1)
        return Double(state.xp - lo) / Double(max(1, hi - lo))
    }

    var xpToNext: Int { Self.xpNeeded(forLevel: level + 1) - state.xp }

    var rankTitle: String {
        switch level {
        case 1: return "Homebody"
        case 2: return "Wanderer"
        case 3...4: return "Scout"
        case 5...6: return "Pathfinder"
        case 7...9: return "Trailblazer"
        case 10...14: return "Adventurer"
        default: return "Legend"
        }
    }

    var currentStreak: Int {
        let days = Set(state.journal.map { Self.dayKey($0.date) })
        var date = Date()
        if !days.contains(Self.dayKey(date)) {
            date = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
        }
        var streak = 0
        while days.contains(Self.dayKey(date)) {
            streak += 1
            date = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
        }
        return streak
    }

    var bestStreak: Int {
        let days = Set(state.journal.map { Calendar.current.startOfDay(for: $0.date) }).sorted()
        var best = 0, run = 0
        var prev: Date?
        for d in days {
            if let p = prev, Calendar.current.date(byAdding: .day, value: 1, to: p) == d { run += 1 } else { run = 1 }
            best = max(best, run)
            prev = d
        }
        return best
    }

    func count(for vibe: Vibe) -> Int { state.journal.filter { $0.vibe == vibe }.count }

    var badges: [Badge] {
        let total = state.journal.count
        let photos = state.journal.filter { $0.photoFile != nil }.count
        let vibesTried = Set(state.journal.map { $0.vibe }).count
        return [
            Badge(id: "first", name: "First Step", detail: "Complete your first quest", icon: "shoe.2", earned: total >= 1),
            Badge(id: "ten", name: "Regular", detail: "Complete 10 quests", icon: "10.circle", earned: total >= 10),
            Badge(id: "fifty", name: "Seasoned", detail: "Complete 50 quests", icon: "star.circle", earned: total >= 50),
            Badge(id: "streak3", name: "On a Roll", detail: "3-day streak", icon: "flame", earned: bestStreak >= 3),
            Badge(id: "streak7", name: "Week Warrior", detail: "7-day streak", icon: "flame.fill", earned: bestStreak >= 7),
            Badge(id: "streak30", name: "Unstoppable", detail: "30-day streak", icon: "bolt.heart", earned: bestStreak >= 30),
            Badge(id: "photo10", name: "Shutterbug", detail: "10 quests with photo proof", icon: "camera", earned: photos >= 10),
            Badge(id: "allvibes", name: "Renaissance", detail: "Complete a quest in every vibe", icon: "sparkles", earned: vibesTried == Vibe.allCases.count),
            Badge(id: "bold5", name: "Brave Heart", detail: "5 Bold quests", icon: "bolt.shield", earned: count(for: .bold) >= 5),
            Badge(id: "connect5", name: "People Person", detail: "5 Connect quests", icon: "person.3", earned: count(for: .connect) >= 5),
        ]
    }

    func resetAll() {
        try? FileManager.default.removeItem(at: photoDir)
        try? FileManager.default.createDirectory(at: photoDir, withIntermediateDirectories: true)
        state = SaveState()
        state.onboarded = true
        save()
    }
}
