import UIKit

/// A subject lifted out of a photo by VisionKit.
struct LiftedSubject: Identifiable, Hashable {
    let id = UUID()
    let bounds: CGRect
    let thumbnail: UIImage

    static func == (l: LiftedSubject, r: LiftedSubject) -> Bool { l.id == r.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

/// Everything extracted from one photo.
struct AnalysisSummary {
    var transcript: String
    var subjects: [LiftedSubject]
    var wordCount: Int { transcript.split { $0.isWhitespace || $0.isNewline }.count }
    var isEmpty: Bool { transcript.isEmpty && subjects.isEmpty }
}

/// A persisted sticker (PNG with transparent background).
struct Sticker: Identifiable, Codable, Hashable {
    let id: UUID
    let fileName: String
    let createdAt: Date
}

enum AnalysisState {
    case idle
    case analyzing
    case ready(AnalysisSummary)
    case unsupported
    case failed(String)
}
