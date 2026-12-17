import SwiftUI
import StoreKit

struct PacksView: View {
    @EnvironmentObject var store: StoreManager
    @EnvironmentObject var game: GameStore

    var body: some View {
        NavigationStack {
            List {
                if !store.ownsBundle {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("All Packs", systemImage: "sparkles").font(.title3.bold())
                            Text("Every current and future quest pack, plus 3 rerolls a day.")
                                .foregroundStyle(.secondary)
                            buyButton(productID: QuestCatalog.bundleProductID, fallback: "Get All Packs")
                        }
                        .padding(.vertical, 6)
                    }
                }

                Section("Quest packs") {
                    ForEach(QuestCatalog.packs) { pack in
                        let count = QuestCatalog.all.filter { $0.packID == pack.id }.count
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: pack.icon)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(Color.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                                    .foregroundStyle(.orange)
                                VStack(alignment: .leading) {
                                    Text(pack.name).font(.headline)
                                    Text("\(count) quests · \(pack.tagline)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if store.isUnlocked(pack) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                }
                            }
                            if let pid = pack.productID, !store.isUnlocked(pack) {
                                buyButton(productID: pid, fallback: "Unlock")
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section {
                    Button("Restore purchases") { Task { await store.restore() } }
                } footer: {
                    if let err = store.lastError {
                        Text(err)
                    }
                }
            }
            .navigationTitle("Quest Packs")
            .onChange(of: store.unlockedPackIDs) { _, ids in
                game.refreshIfNeeded(unlockedPacks: ids)
            }
        }
    }

    @ViewBuilder
    private func buyButton(productID: String, fallback: String) -> some View {
        if let product = store.product(for: productID) {
            Button {
                Task { await store.buy(product) }
            } label: {
                Text("\(fallback) · \(product.displayPrice)").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        } else {
            Text("Available on the App Store build")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
