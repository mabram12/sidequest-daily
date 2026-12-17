import Foundation
import SwiftUI

enum Vibe: String, CaseIterable, Codable, Identifiable {
    case explore, create, connect, learn, chill, bold

    var id: String { rawValue }

    var title: String {
        switch self {
        case .explore: return "Explore"
        case .create: return "Create"
        case .connect: return "Connect"
        case .learn: return "Learn"
        case .chill: return "Chill"
        case .bold: return "Bold"
        }
    }

    var icon: String {
        switch self {
        case .explore: return "map"
        case .create: return "paintbrush.pointed"
        case .connect: return "person.2"
        case .learn: return "lightbulb"
        case .chill: return "leaf"
        case .bold: return "bolt.fill"
        }
    }

    var color: Color {
        switch self {
        case .explore: return .orange
        case .create: return .pink
        case .connect: return .blue
        case .learn: return .purple
        case .chill: return .green
        case .bold: return .red
        }
    }
}

enum TimeSlot: String, Codable, CaseIterable {
    case morning, afternoon, evening, night

    static func current(_ date: Date = Date()) -> TimeSlot {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<22: return .evening
        default: return .night
        }
    }

    var title: String { rawValue.capitalized }
}

enum Difficulty: Int, Codable, CaseIterable {
    case easy = 1, medium = 2, hard = 3

    var xp: Int { self == .easy ? 40 : (self == .medium ? 75 : 120) }
    var label: String { self == .easy ? "Easy" : (self == .medium ? "Medium" : "Hard") }
}

struct Quest: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let detail: String
    let vibe: Vibe
    let difficulty: Difficulty
    /// Empty means any time of day works.
    let slots: [TimeSlot]
    let packID: String

    var xp: Int { difficulty.xp }

    func fits(_ slot: TimeSlot) -> Bool { slots.isEmpty || slots.contains(slot) }
}

struct QuestPack: Identifiable, Hashable {
    let id: String
    let name: String
    let tagline: String
    let icon: String
    let productID: String?   // nil = free

    var isFree: Bool { productID == nil }
}

struct JournalEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    let questID: String
    let title: String
    let vibe: Vibe
    let xp: Int
    let date: Date
    var note: String
    var photoFile: String?
}

struct Badge: Identifiable {
    let id: String
    let name: String
    let detail: String
    let icon: String
    let earned: Bool
}
