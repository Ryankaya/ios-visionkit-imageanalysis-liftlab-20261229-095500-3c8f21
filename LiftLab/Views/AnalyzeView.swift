import SwiftUI
import PhotosUI

struct AnalyzeView: View {
    @ObservedObject var viewModel: AnalyzeViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    photoArea
                    resultArea
                }
                .padding()
            }
            .navigationTitle("LiftLab")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(selection: $viewModel.pickerItem, matching: .images) {
                        Label("Choose Photo", systemImage: "photo.badge.plus")
                    }
                }
            }
        }
    }

    @ViewBuilder private var photoArea: some View {
        if let image = viewModel.image {
            InteractiveImageView(image: image, interaction: viewModel.interaction)
                .frame(height: 340)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(alignment: .topTrailing) {
                    if case .analyzing = viewModel.state { ProgressView().padding(10) }
                }
            Text("Touch and hold a subject to lift it. Tap text to select it.")
                .font(.footnote).foregroundStyle(.secondary)
        } else {
            VStack(spacing: 10) {
                Image(systemName: "photo.on.rectangle.angled").font(.system(size: 44))
                Text("Pick a photo").font(.headline)
                Text("LiftLab finds the subjects and text in your picture, then saves cutouts as stickers.")
                    .font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 260)
            .background(RoundedRectangle(cornerRadius: 16).fill(.quaternary))
        }
    }

    @ViewBuilder private var resultArea: some View {
        switch viewModel.state {
        case .idle, .analyzing:
            EmptyView()
        case .unsupported:
            Label("Image analysis isn't supported on this device or simulator.", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.orange)
        case .failed(let message):
            Label(message, systemImage: "xmark.octagon").foregroundStyle(.red)
        case .ready(let summary):
            VStack(alignment: .leading, spacing: 14) {
                if summary.isEmpty {
                    Text("Nothing detected in this photo.").foregroundStyle(.secondary)
                }
                if !summary.subjects.isEmpty { subjectsSection(summary) }
                if !summary.transcript.isEmpty { transcriptSection(summary) }
                if let msg = viewModel.statusMessage {
                    Text(msg).font(.footnote).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func subjectsSection(_ summary: AnalysisSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Subjects (\(summary.subjects.count))").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(summary.subjects) { subject in
                        let selected = viewModel.selectedSubjectIDs.contains(subject.id)
                        Image(uiImage: subject.thumbnail)
                            .resizable().scaledToFit()
                            .frame(width: 84, height: 84)
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 12).fill(.quaternary))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.accentColor, lineWidth: selected ? 3 : 0))
                            .onTapGesture { viewModel.toggle(subject) }
                            .accessibilityLabel("Subject")
                            .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
            Button {
                Task { await viewModel.saveSticker() }
            } label: {
                Label(viewModel.selectedSubjectIDs.isEmpty ? "Save all as sticker" : "Save selected as sticker",
                      systemImage: "square.and.arrow.down")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func transcriptSection(_ summary: AnalysisSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Text (\(summary.wordCount) words)").font(.headline)
                Spacer()
                ShareLink(item: summary.transcript) { Image(systemName: "square.and.arrow.up") }
            }
            Text(summary.transcript).textSelection(.enabled)
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(.quaternary))
        }
    }
}
