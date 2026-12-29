import SwiftUI

@main
struct LiftLabApp: App {
    @StateObject private var shelf = StickerShelfViewModel(store: StickerStore())

    var body: some Scene {
        WindowGroup {
            RootTabView(shelf: shelf)
        }
    }
}
