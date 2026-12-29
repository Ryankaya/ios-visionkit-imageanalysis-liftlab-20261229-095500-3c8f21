import SwiftUI

struct StickerShelfView: View {
    @ObservedObject var viewModel: StickerShelfViewModel
    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.stickers.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles").font(.largeTitle)
                        Text("No stickers yet").font(.headline)
                        Text("Lift a subject from a photo and save it here.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.stickers) { sticker in
                                cell(sticker)
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle("Stickers")
            .alert("Error", isPresented: Binding(get: { viewModel.errorMessage != nil },
                                                  set: { if !$0 { viewModel.errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(viewModel.errorMessage ?? "") }
        }
    }

    private func cell(_ sticker: Sticker) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14).fill(.quaternary)
            if let img = viewModel.image(for: sticker) {
                Image(uiImage: img).resizable().scaledToFit().padding(8)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .contextMenu {
            ShareLink(item: viewModel.fileURL(for: sticker)) { Label("Share", systemImage: "square.and.arrow.up") }
            Button(role: .destructive) { viewModel.remove(sticker) } label: { Label("Delete", systemImage: "trash") }
        }
    }
}
