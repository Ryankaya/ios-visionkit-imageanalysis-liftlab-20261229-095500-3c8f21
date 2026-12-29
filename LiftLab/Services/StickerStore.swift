import UIKit

/// Persists stickers as PNG files plus a JSON index in Application Support.
final class StickerStore {
    private let directory: URL
    private var indexURL: URL { directory.appendingPathComponent("index.json") }

    init(fileManager: FileManager = .default) {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        directory = base.appendingPathComponent("Stickers", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func load() -> [Sticker] {
        guard let data = try? Data(contentsOf: indexURL),
              let items = try? JSONDecoder().decode([Sticker].self, from: data) else { return [] }
        return items.sorted { $0.createdAt > $1.createdAt }
    }

    func add(_ image: UIImage, to existing: [Sticker]) throws -> [Sticker] {
        guard let png = image.pngData() else { throw CocoaError(.fileWriteUnknown) }
        let sticker = Sticker(id: UUID(), fileName: "\(UUID().uuidString).png", createdAt: Date())
        try png.write(to: url(for: sticker), options: .atomic)
        let updated = [sticker] + existing
        try save(updated)
        return updated
    }

    func remove(_ sticker: Sticker, from existing: [Sticker]) throws -> [Sticker] {
        try? FileManager.default.removeItem(at: url(for: sticker))
        let updated = existing.filter { $0.id != sticker.id }
        try save(updated)
        return updated
    }

    func url(for sticker: Sticker) -> URL { directory.appendingPathComponent(sticker.fileName) }

    func image(for sticker: Sticker) -> UIImage? { UIImage(contentsOfFile: url(for: sticker).path) }

    private func save(_ items: [Sticker]) throws {
        try JSONEncoder().encode(items).write(to: indexURL, options: .atomic)
    }
}
