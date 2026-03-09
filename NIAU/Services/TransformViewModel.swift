import SwiftUI

@MainActor
final class TransformViewModel: ObservableObject {
    let originalImage: UIImage
    let fashionHairResult: FashionHairResult?

    @Published var selectedCategory: TransformCategory = .hairstyle
    @Published var isGenerating = false
    @Published var generatingOptionId: UUID?
    @Published var results: [TransformResult] = []
    @Published var error: String?
    @Published var selectedResult: TransformResult?

    var options: [TransformOption] {
        var list: [TransformOption] = []

        if let result = fashionHairResult {
            // ヘアスタイル
            for proposal in result.hairstyleProposals {
                list.append(TransformOption(
                    title: proposal.title,
                    prompt: "髪型を「\(proposal.title)」に変更してください。\(proposal.description) オーダー: \(proposal.orderTip)",
                    category: .hairstyle
                ))
            }

            // ファッション
            for proposal in result.fashionProposals {
                let items = proposal.keyItems.joined(separator: "、")
                list.append(TransformOption(
                    title: proposal.title,
                    prompt: "服装を「\(proposal.title)」スタイルに変更してください。\(proposal.description) キーアイテム: \(items)",
                    category: .fashion
                ))
            }

            // トータル
            if let firstHair = result.hairstyleProposals.first,
               let firstFashion = result.fashionProposals.first {
                list.append(TransformOption(
                    title: "おすすめトータルコーデ",
                    prompt: "髪型を「\(firstHair.title)」に、服装を「\(firstFashion.title)」スタイルに変更してください。全体的に洗練された印象にしてください。",
                    category: .overall
                ))
            }
        }

        return list
    }

    var filteredOptions: [TransformOption] {
        options.filter { $0.category == selectedCategory }
    }

    init(originalImage: UIImage, fashionHairResult: FashionHairResult?) {
        self.originalImage = originalImage
        self.fashionHairResult = fashionHairResult
    }

    func generate(option: TransformOption) async {
        // 既に生成済みならそれを表示
        if let existing = results.first(where: { $0.option.id == option.id }) {
            selectedResult = existing
            return
        }

        isGenerating = true
        generatingOptionId = option.id
        error = nil

        do {
            guard let imageData = originalImage.jpegData(compressionQuality: 0.8) else {
                throw GeminiError.noImage
            }

            let image = try await GeminiService.shared.generateStyledImage(
                originalImageData: imageData,
                prompt: option.prompt
            )

            let result = TransformResult(option: option, image: image)
            results.append(result)
            selectedResult = result
        } catch {
            self.error = error.localizedDescription
        }

        isGenerating = false
        generatingOptionId = nil
    }
}
