import SwiftUI
import PhotosUI
import VisionKit

@MainActor
final class AnalyzeViewModel: ObservableObject {
    @Published var pickerItem: PhotosPickerItem? {
        didSet { if pickerItem != nil { Task { await loadPickedPhoto() } } }
    }
    @Published private(set) var image: UIImage?
    @Published private(set) var state: AnalysisState = .idle
    let interaction = ImageAnalysisInteraction()
    @Published var selectedSubjectIDs: Set<UUID> = []
    @Published var statusMessage: String?

    private let service: ImageAnalysing
    private let shelf: StickerShelfViewModel
    private var analysisSubjects: [ImageAnalysisInteraction.Subject] = []

    init(service: ImageAnalysing, shelf: StickerShelfViewModel) {
        self.service = service
        self.shelf = shelf
    }

    var summary: AnalysisSummary? {
        if case .ready(let s) = state { return s }
        return nil
    }

    var canSaveSticker: Bool { summary?.subjects.isEmpty == false }

    private func loadPickedPhoto() async {
        guard let item = pickerItem else { return }
        defer { pickerItem = nil }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let ui = UIImage(data: data) else {
                state = .failed("That photo couldn't be read.")
                return
            }
            image = ui
            await analyze(ui)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    private func analyze(_ ui: UIImage) async {
        guard service.isSupported else { state = .unsupported; return }
        state = .analyzing
        selectedSubjectIDs = []
        statusMessage = nil
        do {
            let result = try await service.analyze(ui)
            interaction.analysis = result
            let subjects = await interaction.subjects
            analysisSubjects = Array(subjects)
            var lifted: [LiftedSubject] = []
            var kept: [ImageAnalysisInteraction.Subject] = []
            for subject in analysisSubjects {
                if let thumb = try? await interaction.image(for: [subject]) {
                    lifted.append(LiftedSubject(bounds: subject.bounds, thumbnail: thumb))
                    kept.append(subject)
                }
            }
            analysisSubjects = kept
            let summary = AnalysisSummary(transcript: result.transcript, subjects: lifted)
            state = .ready(summary)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func toggle(_ subject: LiftedSubject) {
        if selectedSubjectIDs.contains(subject.id) { selectedSubjectIDs.remove(subject.id) }
        else { selectedSubjectIDs.insert(subject.id) }
    }

    /// Saves the selected subjects (or all, if none selected) as one transparent sticker.
    func saveSticker() async {
        guard let summary else { return }
        var chosen: [ImageAnalysisInteraction.Subject] = []
        for (i, item) in summary.subjects.enumerated()
        where selectedSubjectIDs.isEmpty || selectedSubjectIDs.contains(item.id) {
            if analysisSubjects.indices.contains(i) { chosen.append(analysisSubjects[i]) }
        }
        guard !chosen.isEmpty else { return }
        do {
            let cut = try await interaction.image(for: Set(chosen))
            shelf.add(cut)
            statusMessage = "Saved to Stickers"
        } catch {
            statusMessage = "Lift failed: \(error.localizedDescription)"
        }
    }
}
