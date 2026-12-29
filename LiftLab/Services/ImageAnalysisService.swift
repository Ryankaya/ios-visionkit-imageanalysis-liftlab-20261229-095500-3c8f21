import UIKit
import VisionKit

protocol ImageAnalysing {
    var isSupported: Bool { get }
    func analyze(_ image: UIImage) async throws -> ImageAnalysis
}

/// Wraps VisionKit's ImageAnalyzer (Live Text + Subject Lifting).
struct ImageAnalysisService: ImageAnalysing {
    private let analyzer = ImageAnalyzer()

    var isSupported: Bool { ImageAnalyzer.isSupported }

    func analyze(_ image: UIImage) async throws -> ImageAnalysis {
        let config = ImageAnalyzer.Configuration([.text])
        return try await analyzer.analyze(image, configuration: config)
    }
}
