import SwiftUI

@main
struct SideQuestApp: App {
    @StateObject private var game = GameStore()
    @StateObject private var store = StoreManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(game)
                .environmentObject(store)
                .task { await store.start() }
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "flag.checkered") }
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.closed") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
            PacksView()
                .tabItem { Label("Packs", systemImage: "shippingbox") }
        }
    }
}
