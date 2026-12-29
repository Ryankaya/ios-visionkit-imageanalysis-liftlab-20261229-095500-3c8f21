import SwiftUI

struct RootTabView: View {
    @ObservedObject var shelf: StickerShelfViewModel
    @StateObject private var analyze: AnalyzeViewModel

    init(shelf: StickerShelfViewModel) {
        self.shelf = shelf
        _analyze = StateObject(wrappedValue: AnalyzeViewModel(service: ImageAnalysisService(), shelf: shelf))
    }

    var body: some View {
        TabView {
            AnalyzeView(viewModel: analyze)
                .tabItem { Label("Lift", systemImage: "wand.and.stars") }
            StickerShelfView(viewModel: shelf)
                .tabItem { Label("Stickers", systemImage: "square.grid.2x2") }
        }
    }
}
