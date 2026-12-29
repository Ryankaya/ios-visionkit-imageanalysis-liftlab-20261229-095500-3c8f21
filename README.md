# LiftLab

Photo analysis demo built on **VisionKit's `ImageAnalyzer`** (Live Text + Subject Lifting).

Pick a photo and LiftLab:
- hosts it in an `ImageAnalysisInteraction`, so long-press lifts a subject and text is selectable in place;
- lists every detected subject as a thumbnail and the full text transcript (shareable);
- saves chosen subjects as transparent-background PNG stickers, stored on device and shareable from a grid.

## Architecture (MVVM)
- **Models**: `LiftedSubject`, `AnalysisSummary`, `Sticker`, `AnalysisState`
- **Services**: `ImageAnalysisService` (VisionKit, behind the `ImageAnalysing` protocol), `StickerStore` (PNG + JSON persistence)
- **ViewModels**: `AnalyzeViewModel`, `StickerShelfViewModel` (`@MainActor`)
- **Views**: SwiftUI only; `InteractiveImageView` bridges `ImageAnalysisInteraction`

## Requirements
iOS 17+, a physical device with Neural Engine for analysis (the simulator reports it as unsupported and the app shows that state). Project generated with XcodeGen: `xcodegen generate`.

## Apple documentation
- [ImageAnalyzer](https://developer.apple.com/documentation/visionkit/imageanalyzer)
- [ImageAnalysisInteraction](https://developer.apple.com/documentation/visionkit/imageanalysisinteraction)
- [Enabling Live Text interactions with images](https://developer.apple.com/documentation/visionkit/enabling-live-text-interactions-with-images)
