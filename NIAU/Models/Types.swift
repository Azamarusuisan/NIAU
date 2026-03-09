import UIKit

// MARK: - Input Types

enum Gender: String, CaseIterable, Codable {
    case male
    case female
    case other

    var label: String {
        switch self {
        case .male: return "メンズ"
        case .female: return "レディース"
        case .other: return "指定しない"
        }
    }

    var apiLabel: String {
        switch self {
        case .male: return "男性"
        case .female: return "女性"
        case .other: return "指定なし"
        }
    }
}

enum Impression: String, CaseIterable, Codable, Identifiable {
    case clean = "清潔感"
    case mature = "大人っぽい"
    case korean = "韓国系"
    case mode = "モード"
    case natural = "ナチュラル"
    case attractive = "モテ系"
    case elegant = "上品"

    var id: String { rawValue }
    var label: String { rawValue }
}

enum ConsultCategory: String, CaseIterable, Codable, Identifiable {
    case fashion
    case hairstyle
    case beautyMedical = "beauty-medical"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .fashion: return "ファッション"
        case .hairstyle: return "ヘアスタイル"
        case .beautyMedical: return "美容医療の相談準備"
        }
    }
}

struct DiagnoseInput {
    var imageData: Data?
    var gender: Gender = .other
    var impressions: Set<Impression> = []
    var categories: Set<ConsultCategory> = []
    var freeText: String = ""
}

// MARK: - Response Types

struct CurrentImpressionSummary: Codable {
    let overall: String
    let features: [String]
    let strengths: [String]
}

struct ImpressionGap: Codable {
    let current: String
    let desired: String
    let gap: String
    let advice: String
}

struct FashionProposal: Codable, Identifiable {
    var id: String { title }
    let title: String
    let description: String
    let keyItems: [String]
    let avoidItems: [String]
}

struct HairstyleProposal: Codable, Identifiable {
    var id: String { title }
    let title: String
    let description: String
    let styling: String
    let orderTip: String
}

struct StylingAdvice: Codable, Identifiable {
    var id: String { category }
    let category: String
    let advice: String
}

struct FashionHairResult: Codable {
    let currentImpression: CurrentImpressionSummary
    let impressionGap: ImpressionGap
    let fashionProposals: [FashionProposal]
    let hairstyleProposals: [HairstyleProposal]
    let avoidDirections: [String]
    let stylingAdvices: [StylingAdvice]
    let memoForProfessional: String
}

struct GeneralOption: Codable, Identifiable {
    var id: String { name }
    let name: String
    let description: String
    let considerations: [String]
}

struct BeautyMedicalResult: Codable {
    let currentImpression: CurrentImpressionSummary
    let impressionGap: ImpressionGap
    let concernSummary: String
    let checkpoints: [String]
    let generalOptions: [GeneralOption]
    let riskConsiderations: [String]
    let consultationMemo: String
    let disclaimer: String
}

struct AnalyzeResponse {
    var fashionHair: FashionHairResult?
    var beautyMedical: BeautyMedicalResult?
}

// MARK: - Style Transform (画像編集)

enum TransformCategory: String, CaseIterable, Identifiable {
    case hairstyle = "ヘアスタイル"
    case fashion = "ファッション"
    case overall = "トータル"

    var id: String { rawValue }
    var label: String { rawValue }

    var icon: String {
        switch self {
        case .hairstyle: return "scissors"
        case .fashion: return "tshirt.fill"
        case .overall: return "sparkles"
        }
    }
}

struct TransformOption: Identifiable {
    let id = UUID()
    let title: String
    let prompt: String
    let category: TransformCategory
}

struct TransformResult: Identifiable {
    let id = UUID()
    let option: TransformOption
    let image: UIImage
}
