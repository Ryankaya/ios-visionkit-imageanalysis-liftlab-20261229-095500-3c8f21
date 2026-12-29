import SwiftUI

@MainActor
final class StickerShelfViewModel: ObservableObject {
    @Published private(set) var stickers: [Sticker] = []
    @Published var errorMessage: String?

    private let store: StickerStore

    init(store: StickerStore) {
        self.store = store
        stickers = store.load()
    }

    func add(_ image: UIImage) {
        do { stickers = try store.add(image, to: stickers) }
        catch { errorMessage = "Couldn't save sticker: \(error.localizedDescription)" }
    }

    func remove(_ sticker: Sticker) {
        do { stickers = try store.remove(sticker, from: stickers) }
        catch { errorMessage = "Couldn't delete sticker: \(error.localizedDescription)" }
    }

    func image(for sticker: Sticker) -> UIImage? { store.image(for: sticker) }
    func fileURL(for sticker: Sticker) -> URL { store.url(for: sticker) }
}
