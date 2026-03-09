import Foundation

actor GeminiService {
    static let shared = GeminiService()

    private let apiKey: String

    private init() {
        self.apiKey = Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String ?? ""
    }

    private var isDemo: Bool {
        apiKey.isEmpty || apiKey == "YOUR_GEMINI_API_KEY_HERE"
    }

    // MARK: - Public

    func analyze(input: DiagnoseInput) async throws -> AnalyzeResponse {
        guard input.imageData != nil else {
            throw GeminiError.noImage
        }

        // デモモード: APIキー未設定時はモックデータを返す
        if isDemo {
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2秒待ってリアル感を出す
            return Self.mockResponse(input: input)
        }

        var response = AnalyzeResponse()
        let base64 = input.imageData!.base64EncodedString()

        let needsFashionHair = input.categories.contains(.fashion) || input.categories.contains(.hairstyle)

        if needsFashionHair {
            let prompt = Self.buildFashionHairPrompt(input: input)
            let raw = try await callGemini(prompt: prompt, imageBase64: base64)
            response.fashionHair = try Self.decode(FashionHairResult.self, from: raw)
        }

        if input.categories.contains(.beautyMedical) {
            let prompt = Self.buildBeautyMedicalPrompt(input: input)
            let raw = try await callGemini(prompt: prompt, imageBase64: base64)
            response.beautyMedical = try Self.decode(BeautyMedicalResult.self, from: raw)
        }

        return response
    }

    // MARK: - Image Generation (Style Transform)

    func generateStyledImage(originalImageData: Data, prompt: String) async throws -> UIImage {
        if isDemo {
            try await Task.sleep(nanoseconds: 2_500_000_000)
            // デモ: 元画像をセピア風に加工して返す
            return Self.mockTransformedImage(from: originalImageData)
        }

        let base64 = originalImageData.base64EncodedString()
        let editPrompt = """
        この人物の写真を編集してください。人物の顔の特徴や肌の色は変えずに、以下の変更だけを自然に適用してください：
        \(prompt)
        写真のリアリティを保ち、自然な仕上がりにしてください。背景はそのままにしてください。
        """

        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=\(apiKey)")!

        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": editPrompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": base64
                            ]
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "responseModalities": ["TEXT", "IMAGE"]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 120

        let (data, httpResponse) = try await URLSession.shared.data(for: request)

        guard let response = httpResponse as? HTTPURLResponse, response.statusCode == 200 else {
            throw GeminiError.apiError
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else {
            throw GeminiError.parseError
        }

        // 画像パートを探す
        for part in parts {
            if let inlineData = part["inline_data"] as? [String: Any],
               let imageBase64 = inlineData["data"] as? String,
               let imageData = Data(base64Encoded: imageBase64),
               let image = UIImage(data: imageData) {
                return image
            }
        }

        throw GeminiError.imageGenerationFailed
    }

    private static func mockTransformedImage(from data: Data) -> UIImage {
        guard let original = UIImage(data: data),
              let ciImage = CIImage(image: original) else {
            return UIImage(systemName: "photo")!
        }
        // 少し色味を変えてデモ感を出す
        let filter = CIFilter(name: "CIColorControls")!
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(0.05, forKey: kCIInputSaturationKey + "") // warmth
        filter.setValue(1.05, forKey: kCIInputContrastKey)
        filter.setValue(0.02, forKey: kCIInputBrightnessKey)

        let context = CIContext()
        if let output = filter.outputImage,
           let cgImage = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cgImage)
        }
        return original
    }

    // MARK: - API Call

    private func callGemini(prompt: String, imageBase64: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw GeminiError.noApiKey
        }

        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=\(apiKey)")!

        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": imageBase64
                            ]
                        ]
                    ]
                ]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 60

        let (data, httpResponse) = try await URLSession.shared.data(for: request)

        guard let response = httpResponse as? HTTPURLResponse, response.statusCode == 200 else {
            throw GeminiError.apiError
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw GeminiError.parseError
        }

        return Self.extractJSON(from: text)
    }

    // MARK: - Helpers

    private static func extractJSON(from text: String) -> String {
        if let range = text.range(of: "```json\\s*", options: .regularExpression),
           let endRange = text.range(of: "\\s*```", options: .regularExpression, range: range.upperBound..<text.endIndex) {
            return String(text[range.upperBound..<endRange.lowerBound])
        }
        return text
    }

    private static func decode<T: Decodable>(_ type: T.Type, from string: String) throws -> T {
        guard let data = string.data(using: .utf8) else {
            throw GeminiError.parseError
        }
        return try JSONDecoder().decode(type, from: data)
    }

    // MARK: - Prompts

    private static let safetyPreamble = """
    あなたはパーソナルスタイリングとビューティーアドバイザーのAIアシスタントです。
    以下のルールを必ず守ってください：
    - 医療診断や施術の断定推奨は絶対に行わないでください
    - 美容医療については「一般的な選択肢の整理」「相談前の準備」に限定してください
    - 結果は「断定」ではなく「選択肢の提示」としてください
    - 丁寧で親しみやすい日本語で回答してください
    - ポジティブな表現を心がけ、コンプレックスを否定しないでください
    """

    private static func buildFashionHairPrompt(input: DiagnoseInput) -> String {
        let impressionList = input.impressions.map(\.label).joined(separator: "、")
        let categoryList = [
            input.categories.contains(.fashion) ? "ファッション" : nil,
            input.categories.contains(.hairstyle) ? "ヘアスタイル" : nil
        ].compactMap { $0 }.joined(separator: "、")

        return """
        \(safetyPreamble)

        ユーザーの写真を分析し、以下の情報をもとにパーソナルスタイリング提案を行ってください。

        【ユーザー情報】
        - 性別/表現: \(input.gender.apiLabel)
        - なりたい印象: \(impressionList)
        - 相談カテゴリ: \(categoryList)
        - 自由記述: \(input.freeText.isEmpty ? "なし" : input.freeText)

        以下のJSON形式で回答してください。JSON以外のテキストは含めないでください。

        {
          "currentImpression": {
            "overall": "現在の全体的な印象を1-2文で",
            "features": ["顔や雰囲気の特徴を3つ"],
            "strengths": ["活かせる魅力ポイントを3つ"]
          },
          "impressionGap": {
            "current": "現在の印象を一言で",
            "desired": "なりたい印象を一言で",
            "gap": "ギャップの説明",
            "advice": "ギャップを埋めるための全体的なアドバイス"
          },
          "fashionProposals": [
            {
              "title": "スタイル提案のタイトル",
              "description": "具体的な説明",
              "keyItems": ["おすすめアイテム3つ"],
              "avoidItems": ["避けた方がよいアイテム2つ"]
            }
          ],
          "hairstyleProposals": [
            {
              "title": "髪型の名称",
              "description": "似合う理由と特徴",
              "styling": "スタイリング方法",
              "orderTip": "美容師に伝えるオーダー方法"
            }
          ],
          "avoidDirections": ["避けた方がよい方向性を3つ"],
          "stylingAdvices": [
            {
              "category": "カテゴリ名",
              "advice": "具体的なアドバイス"
            }
          ],
          "memoForProfessional": "美容師やショップ店員に見せる用のメモ（200文字程度）"
        }

        fashionProposalsは3つ、hairstyleProposalsは3つ、stylingAdvicesは3つ生成してください。
        """
    }

    private static func buildBeautyMedicalPrompt(input: DiagnoseInput) -> String {
        let impressionList = input.impressions.map(\.label).joined(separator: "、")

        return """
        \(safetyPreamble)

        【重要な制約】
        - あなたは医師ではありません。医療判断や施術推奨は行わないでください。
        - 一般的な情報整理と相談準備の支援のみ行ってください。
        - 施術名を挙げる場合は「〜という選択肢もあるようです」のような表現にしてください。
        - 必ずリスクや注意点も併記してください。

        ユーザーの写真と情報をもとに、美容医療の相談準備を支援してください。

        【ユーザー情報】
        - 性別/表現: \(input.gender.apiLabel)
        - なりたい印象: \(impressionList)
        - 自由記述（悩み・不安など）: \(input.freeText.isEmpty ? "なし" : input.freeText)

        以下のJSON形式で回答してください。JSON以外のテキストは含めないでください。

        {
          "currentImpression": {
            "overall": "現在の全体的な印象を1-2文で",
            "features": ["特徴を3つ"],
            "strengths": ["活かせるポイントを3つ"]
          },
          "impressionGap": {
            "current": "現在の印象",
            "desired": "なりたい印象",
            "gap": "差分の説明",
            "advice": "全体的なアドバイス"
          },
          "concernSummary": "悩みを整理した要約",
          "checkpoints": ["相談時に医師に確認すべきポイントを5つ"],
          "generalOptions": [
            {
              "name": "一般的な選択肢の名前",
              "description": "概要説明（断定しない表現で）",
              "considerations": ["検討すべき観点を3つ"]
            }
          ],
          "riskConsiderations": ["リスクやダウンタイムの確認観点を4つ"],
          "consultationMemo": "医師に見せる相談メモ（300文字程度、質問形式を含む）",
          "disclaimer": "この内容は一般的な情報整理を目的としたものであり、医療上の判断や施術推奨を行うものではありません。最終判断は必ず医師へご相談ください。"
        }

        generalOptionsは3つ生成してください。
        """
    }

    // MARK: - Mock Data

    private static func mockResponse(input: DiagnoseInput) -> AnalyzeResponse {
        var response = AnalyzeResponse()
        let impressionList = input.impressions.map(\.label).joined(separator: "・")

        let needsFashionHair = input.categories.contains(.fashion) || input.categories.contains(.hairstyle)

        if needsFashionHair {
            response.fashionHair = FashionHairResult(
                currentImpression: CurrentImpressionSummary(
                    overall: "柔らかく親しみやすい雰囲気をお持ちです。自然体でありながら、どこか知的な印象も感じられます。",
                    features: ["やわらかい輪郭", "明るい表情", "バランスの良い顔立ち"],
                    strengths: ["親しみやすさ", "清潔感のある肌", "知的な目元"]
                ),
                impressionGap: ImpressionGap(
                    current: "ナチュラル・親しみやすい",
                    desired: impressionList.isEmpty ? "洗練・大人っぽい" : impressionList,
                    gap: "現在のナチュラルな良さを活かしつつ、ディテールで洗練度を上げることがポイントです。",
                    advice: "シルエットをすっきりさせ、素材感にこだわることで、自然体のまま印象をアップデートできます。"
                ),
                fashionProposals: [
                    FashionProposal(
                        title: "モダンミニマル",
                        description: "無駄を削ぎ落としたシンプルなスタイル。上質な素材のベーシックアイテムを中心に、シルエットの美しさで魅せるコーディネートです。",
                        keyItems: ["オーバーサイズのウールコート", "テーパードスラックス", "白のバンドカラーシャツ"],
                        avoidItems: ["派手なロゴアイテム", "ダメージ加工が強いもの"]
                    ),
                    FashionProposal(
                        title: "スマートカジュアル",
                        description: "きちんと感とリラックス感のバランスが取れたスタイル。デートや友人との食事など幅広いシーンで活躍します。",
                        keyItems: ["ニットポロ", "センタープレスパンツ", "レザーローファー"],
                        avoidItems: ["スウェット素材のパンツ", "スポーツサンダル"]
                    ),
                    FashionProposal(
                        title: "リラクシーモード",
                        description: "あなたの持つナチュラルな魅力を最大限に活かすスタイル。ゆとりのあるシルエットで、こなれた雰囲気を演出します。",
                        keyItems: ["リネンシャツ", "ワイドパンツ", "レザートートバッグ"],
                        avoidItems: ["タイトすぎるシルエット", "光沢の強い素材"]
                    )
                ],
                hairstyleProposals: [
                    HairstyleProposal(
                        title: "マッシュショート",
                        description: "丸みのあるシルエットがお顔の形とマッチし、柔らかさと洗練を両立できるスタイルです。",
                        styling: "ドライ後にワックスを少量取り、毛先に動きをつけます。前髪はサイドに軽く流すと抜け感が出ます。",
                        orderTip: "「重めのマッシュベースで、耳周りはすっきり。前髪は目にかからない長さで」と伝えてください。"
                    ),
                    HairstyleProposal(
                        title: "センターパート",
                        description: "知的で大人っぽい印象を引き出せるスタイル。あなたの顔のバランスの良さを活かせます。",
                        styling: "ドライヤーで根元を立ち上げた後、オイルを毛先中心になじませて艶感を出します。",
                        orderTip: "「センターパートで、顎ラインの長さ。レイヤーを入れて動きを出してほしい」と伝えてください。"
                    ),
                    HairstyleProposal(
                        title: "ニュアンスパーマ",
                        description: "ゆるいパーマでこなれ感をプラス。スタイリングが楽になり、毎日のセットが時短になります。",
                        styling: "タオルドライ後にムースを揉み込み、自然乾燥またはディフューザーで乾かします。",
                        orderTip: "「ゆるめのCカールパーマ。ナチュラルに見える程度で、くせ毛風に」と伝えてください。"
                    )
                ],
                avoidDirections: [
                    "過度に派手な柄やカラーリング — 持ち前の上品さが消えてしまいます",
                    "タイトすぎるシルエット — 窮屈な印象になりやすいです",
                    "奇抜なヘアカラー — ナチュラルな魅力と相性が良くありません"
                ],
                stylingAdvices: [
                    StylingAdvice(category: "カラー選び", advice: "ネイビー、ベージュ、オフホワイトなどの落ち着いたトーンがお似合いです。差し色はテラコッタやカーキがおすすめ。"),
                    StylingAdvice(category: "サイズ感", advice: "ジャストサイズからややリラックスフィットが最適。オーバーサイズは1サイズ上までに抑えると品良くまとまります。"),
                    StylingAdvice(category: "小物使い", advice: "シンプルな腕時計やレザーのブレスレットで品格をプラス。アクセサリーは足しすぎず、1〜2点に絞るのがポイントです。")
                ],
                memoForProfessional: "【お客様の特徴】柔らかく親しみやすい雰囲気。バランスの良い顔立ち。\n【なりたい印象】\(impressionList.isEmpty ? "大人っぽく洗練された印象" : impressionList)\n【ご提案の方向性】ナチュラルな魅力を活かしつつ、シルエットと素材感で洗練度をアップ。過度な装飾は避け、シンプルで上質なスタイリングを推奨。"
            )
        }

        if input.categories.contains(.beautyMedical) {
            response.beautyMedical = BeautyMedicalResult(
                currentImpression: CurrentImpressionSummary(
                    overall: "全体的に健康的で若々しい印象です。自然な表情が魅力的で、バランスの取れたお顔立ちをされています。",
                    features: ["なめらかな肌質", "自然な顔のバランス", "明るい表情"],
                    strengths: ["健康的な肌色", "バランスの良い輪郭", "若々しさ"]
                ),
                impressionGap: ImpressionGap(
                    current: "ナチュラル・若々しい",
                    desired: impressionList.isEmpty ? "より洗練された印象" : impressionList,
                    gap: "現在の自然な良さをベースに、細かいポイントでの変化で印象をアップデートできる可能性があります。",
                    advice: "まずはスキンケアの見直しから始め、必要に応じて専門医に相談されることをおすすめします。"
                ),
                concernSummary: "現在のお悩みを整理すると、「より洗練された印象になりたい」という方向性で、肌質やフェイスラインなどの細かい点での改善を検討されているようです。まずは現状を正しく把握し、どのような選択肢があるかを整理することが大切です。",
                checkpoints: [
                    "現在の肌の状態や体質についての確認",
                    "期待する効果と現実的に見込める効果の差について",
                    "施術後のダウンタイムや日常生活への影響",
                    "費用の総額（複数回必要な場合の合計）",
                    "万が一の場合のアフターケアや保証について"
                ],
                generalOptions: [
                    GeneralOption(
                        name: "スキンケア・美容皮膚科での相談",
                        description: "医療機関でのスキンケア指導や、肌質に合った治療法について相談できるようです。比較的リスクが低い選択肢として検討される方が多いようです。",
                        considerations: ["肌質との相性", "継続的な通院の必要性", "効果が出るまでの期間"]
                    ),
                    GeneralOption(
                        name: "注入系の施術",
                        description: "ヒアルロン酸やボトックスなどの注入系施術は、比較的短時間で変化を感じられる選択肢として知られているようです。",
                        considerations: ["効果の持続期間", "定期的なメンテナンスの必要性", "注入量や部位の適切さ"]
                    ),
                    GeneralOption(
                        name: "レーザー・光治療",
                        description: "肌質改善やトーンアップを目的とした照射系の施術も選択肢の一つとして挙げられることがあるようです。",
                        considerations: ["肌タイプとの適合性", "必要な回数と間隔", "施術後の紫外線対策"]
                    )
                ],
                riskConsiderations: [
                    "施術後の腫れ・赤み・内出血などのダウンタイムがどの程度か",
                    "アレルギーや既往症による影響がないか",
                    "効果が期待通りでなかった場合の対応について",
                    "長期的な副作用やリスクについての確認"
                ],
                consultationMemo: "【ご相談内容】\n現在の印象をベースに、より\(impressionList.isEmpty ? "洗練された" : impressionList)印象を目指したいと考えています。\n\n【確認したいこと】\n・私の肌質や顔立ちに合う施術にはどのようなものがありますか？\n・ダウンタイムはどの程度ですか？仕事への影響は？\n・効果の持続期間と、メンテナンスの頻度を教えてください。\n・総額の費用はどのくらいになりますか？\n・リスクや副作用について詳しく教えてください。",
                disclaimer: "この内容は一般的な情報整理を目的としたものであり、医療上の判断や施術推奨を行うものではありません。最終判断は必ず医師へご相談ください。"
            )
        }

        return response
    }
}

// MARK: - Error

enum GeminiError: LocalizedError {
    case noImage
    case noApiKey
    case apiError
    case parseError
    case imageGenerationFailed

    var errorDescription: String? {
        switch self {
        case .noImage: return "画像が選択されていません"
        case .noApiKey: return "APIキーが設定されていません"
        case .apiError: return "分析中にエラーが発生しました"
        case .parseError: return "分析結果の解析に失敗しました"
        case .imageGenerationFailed: return "画像の生成に失敗しました"
        }
    }
}
