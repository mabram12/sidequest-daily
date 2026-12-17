import Foundation
import StoreKit

@MainActor
final class StoreManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchased: Set<String> = []
    @Published var devUnlocked: Bool {
        didSet { UserDefaults.standard.set(devUnlocked, forKey: "devUnlocked") }
    }
    @Published var lastError: String?

    private var updates: Task<Void, Never>?

    static var allProductIDs: [String] {
        QuestCatalog.packs.compactMap { $0.productID } + [QuestCatalog.bundleProductID]
    }

    init() {
        #if SIDELOAD_BUILD
        devUnlocked = UserDefaults.standard.bool(forKey: "devUnlocked")
        #else
        devUnlocked = false
        #endif
    }

    func start() async {
        guard updates == nil else { return }
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let t) = result {
                    await t.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
        await loadProducts()
        await refreshEntitlements()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: Self.allProductIDs)
                .sorted { $0.price < $1.price }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func refreshEntitlements() async {
        var owned: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.revocationDate == nil {
                owned.insert(t.productID)
            }
        }
        purchased = owned
    }

    func product(for id: String) -> Product? { products.first { $0.id == id } }

    func buy(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let t) = verification {
                    await t.finish()
                    await refreshEntitlements()
                } else {
                    lastError = "Purchase couldn't be verified."
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
        } catch {
            lastError = error.localizedDescription
        }
        await refreshEntitlements()
    }

    // MARK: Access

    var ownsBundle: Bool { devUnlocked || purchased.contains(QuestCatalog.bundleProductID) }

    func isUnlocked(_ pack: QuestPack) -> Bool {
        guard let pid = pack.productID else { return true }
        return ownsBundle || purchased.contains(pid)
    }

    var unlockedPackIDs: Set<String> {
        Set(QuestCatalog.packs.filter { isUnlocked($0) }.map { $0.id })
    }

    var isPremium: Bool { unlockedPackIDs.count > 1 }
}
