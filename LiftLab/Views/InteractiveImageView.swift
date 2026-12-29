import SwiftUI
import VisionKit

/// Hosts a UIImageView with VisionKit's ImageAnalysisInteraction so the
/// user gets the native long-press subject lift and Live Text selection.
struct InteractiveImageView: UIViewRepresentable {
    let image: UIImage
    let interaction: ImageAnalysisInteraction

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.isUserInteractionEnabled = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        interaction.preferredInteractionTypes = .automatic
        view.addInteraction(interaction)
        return view
    }

    func updateUIView(_ view: UIImageView, context: Context) {
        view.image = image
    }
}
