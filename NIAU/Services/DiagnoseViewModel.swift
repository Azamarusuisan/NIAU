import SwiftUI
import PhotosUI

@MainActor
final class DiagnoseViewModel: ObservableObject {
    // Input
    @Published var selectedPhoto: PhotosPickerItem? {
        didSet { loadImage() }
    }
    @Published var selectedImage: UIImage?
    @Published var input = DiagnoseInput()

    // UI State
    @Published var currentStep = 0
    @Published var isAnalyzing = false
    @Published var error: String?
    @Published var result: AnalyzeResponse?
    @Published var showResult = false

    let totalSteps = 3

    var steps: [(title: String, subtitle: String)] {
        [
            ("写真", "お顔が写った写真をアップロード"),
            ("印象", "なりたい印象と相談カテゴリを選択"),
            ("詳細", "悩みや変えたいポイントを教えてください")
        ]
    }

    var canProceed: Bool {
        switch currentStep {
        case 0: return selectedImage != nil
        case 1: return !input.impressions.isEmpty && !input.categories.isEmpty
        case 2: return true
        default: return false
        }
    }

    func nextStep() {
        guard currentStep < totalSteps - 1 else { return }
        currentStep += 1
    }

    func previousStep() {
        guard currentStep > 0 else { return }
        currentStep -= 1
    }

    func clearImage() {
        selectedPhoto = nil
        selectedImage = nil
        input.imageData = nil
    }

    func setCameraImage(_ image: UIImage) {
        selectedImage = image
        input.imageData = image.jpegData(compressionQuality: 0.8)
    }

    func toggleImpression(_ impression: Impression) {
        if input.impressions.contains(impression) {
            input.impressions.remove(impression)
        } else {
            input.impressions.insert(impression)
        }
    }

    func toggleCategory(_ category: ConsultCategory) {
        if input.categories.contains(category) {
            input.categories.remove(category)
        } else {
            input.categories.insert(category)
        }
    }

    func submit() async {
        isAnalyzing = true
        error = nil

        do {
            let response = try await GeminiService.shared.analyze(input: input)
            self.result = response
            self.showResult = true
        } catch {
            self.error = error.localizedDescription
        }

        isAnalyzing = false
    }

    func reset() {
        selectedPhoto = nil
        selectedImage = nil
        input = DiagnoseInput()
        currentStep = 0
        isAnalyzing = false
        error = nil
        result = nil
        showResult = false
    }

    // MARK: - Private

    private func loadImage() {
        guard let item = selectedPhoto else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                // Compress to JPEG for API
                let compressed = image.jpegData(compressionQuality: 0.8)
                self.selectedImage = image
                self.input.imageData = compressed
            }
        }
    }
}
