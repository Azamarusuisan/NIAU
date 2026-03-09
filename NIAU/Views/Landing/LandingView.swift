import SwiftUI

struct LandingView: View {
    @Binding var showDiagnose: Bool

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                heroSection
                categoryGrid
                popularMenuSection
                rankingSection
                reviewSection
                howItWorksSection
                safetySection
                ctaSection
                footerSection
            }
        }
        .background(Color.niauBackground)
        .navigationBarHidden(true)
    }

    // MARK: - Hero (ホットペッパー風バナー)

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Background gradient
            LinearGradient(
                colors: [Color.niauAccent.opacity(0.12), Color.niauAccentBg, Color.niauBackground],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 320)

            VStack(alignment: .leading, spacing: 16) {
                // Logo
                HStack {
                    Text("NIAU")
                        .font(.system(size: 28, weight: .bold))
                        .tracking(3)
                        .foregroundColor(.niauAccent)
                    Spacer()
                    Text("AI診断")
                        .font(NIAUFont.tiny())
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.niauAccent)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }

                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    Text("あなたに似合うを、\nAIで見つける")
                        .font(.system(size: 28, weight: .bold))
                        .lineSpacing(4)
                        .foregroundColor(.niauForeground)

                    Text("写真1枚で似合う服・髪型・印象をAIが提案")
                        .font(NIAUFont.caption())
                        .foregroundColor(.niauMutedForeground)
                }

                Button {
                    showDiagnose = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 14))
                        Text("無料で診断する")
                            .font(NIAUFont.bodyMedium())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.niauAccent)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(20)
        }
    }

    // MARK: - Category Grid (ホットペッパー風カテゴリアイコン)

    private var categoryGrid: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                categoryItem(icon: "tshirt.fill", label: "ファッション", color: Color(red: 0.95, green: 0.55, blue: 0.45))
                categoryItem(icon: "scissors", label: "ヘアスタイル", color: Color(red: 0.55, green: 0.75, blue: 0.85))
                categoryItem(icon: "sparkles", label: "印象分析", color: Color(red: 0.85, green: 0.7, blue: 0.55))
                categoryItem(icon: "cross.case.fill", label: "美容医療\n相談準備", color: Color(red: 0.7, green: 0.8, blue: 0.65))
            }
        }
        .padding(.vertical, 20)
        .background(Color.white)
    }

    private func categoryItem(icon: String, label: String, color: Color) -> some View {
        Button {
            showDiagnose = true
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.niauForeground)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(height: 28)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Popular Menu (人気メニュー風)

    private var popularMenuSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.orange)
                Text("人気の診断メニュー")
                    .font(NIAUFont.heading3())
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    menuCard(
                        title: "似合うファッション診断",
                        subtitle: "あなたの顔立ちに合うスタイルを提案",
                        tag: "人気No.1",
                        tagColor: .orange,
                        icon: "tshirt.fill"
                    )
                    menuCard(
                        title: "垢抜けヘア診断",
                        subtitle: "美容師にそのまま見せるオーダー付き",
                        tag: "おすすめ",
                        tagColor: Color.niauAccent,
                        icon: "scissors"
                    )
                    menuCard(
                        title: "トータル印象チェンジ",
                        subtitle: "服・髪・雰囲気をまとめて提案",
                        tag: "NEW",
                        tagColor: Color(red: 0.3, green: 0.7, blue: 0.5),
                        icon: "sparkles"
                    )
                    menuCard(
                        title: "美容医療の相談準備",
                        subtitle: "カウンセリング前のお悩み整理",
                        tag: "安心サポート",
                        tagColor: Color(red: 0.55, green: 0.75, blue: 0.85),
                        icon: "list.clipboard.fill"
                    )
                }
                .padding(.horizontal, 20)
            }
            .padding(.horizontal, -20)
        }
        .padding(20)
        .background(Color.white)
        .padding(.top, 8)
    }

    private func menuCard(title: String, subtitle: String, tag: String, tagColor: Color, icon: String) -> some View {
        Button {
            showDiagnose = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // Icon area
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(tagColor.opacity(0.08))
                        .frame(height: 80)
                    Image(systemName: icon)
                        .font(.system(size: 28))
                        .foregroundColor(tagColor)
                }

                // Tag
                Text(tag)
                    .font(.system(size: 9, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(tagColor)
                    .foregroundColor(.white)
                    .clipShape(Capsule())

                // Text
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.niauForeground)
                    .lineLimit(2)

                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.niauMutedForeground)
                    .lineLimit(2)
            }
            .frame(width: 160)
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
            )
        }
    }

    // MARK: - Ranking (ランキング風)

    private var rankingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "crown.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.yellow)
                Text("みんなが選んだ「なりたい印象」")
                    .font(NIAUFont.heading3())
                Spacer()
            }

            VStack(spacing: 0) {
                rankingRow(rank: 1, label: "清潔感", percent: 32, medal: "🥇")
                Divider().padding(.horizontal, 8)
                rankingRow(rank: 2, label: "大人っぽい", percent: 24, medal: "🥈")
                Divider().padding(.horizontal, 8)
                rankingRow(rank: 3, label: "韓国系", percent: 18, medal: "🥉")
                Divider().padding(.horizontal, 8)
                rankingRow(rank: 4, label: "ナチュラル", percent: 12, medal: nil)
                Divider().padding(.horizontal, 8)
                rankingRow(rank: 5, label: "モード", percent: 8, medal: nil)
            }
            .padding(.vertical, 4)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
            )
        }
        .padding(20)
    }

    private func rankingRow(rank: Int, label: String, percent: Int, medal: String?) -> some View {
        HStack(spacing: 12) {
            if let medal {
                Text(medal)
                    .font(.system(size: 18))
                    .frame(width: 28)
            } else {
                Text("\(rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.niauMutedForeground)
                    .frame(width: 28)
            }

            Text(label)
                .font(NIAUFont.bodyMedium())
                .foregroundColor(.niauForeground)

            Spacer()

            // Bar
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.niauAccent.opacity(0.2))
                    .frame(width: geo.size.width)
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.niauAccent)
                            .frame(width: geo.size.width * CGFloat(percent) / 100)
                    }
            }
            .frame(width: 80, height: 6)

            Text("\(percent)%")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.niauMutedForeground)
                .frame(width: 36, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Reviews (口コミ風)

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.niauAccent)
                Text("ユーザーの声")
                    .font(NIAUFont.heading3())
                Spacer()
            }

            VStack(spacing: 12) {
                reviewCard(
                    name: "M.Kさん",
                    age: "20代女性",
                    stars: 5,
                    text: "美容室に行く前にこのアプリで診断して、オーダー方法をそのまま見せたら理想通りの髪型にしてもらえました！",
                    category: "ヘアスタイル"
                )
                reviewCard(
                    name: "T.Sさん",
                    age: "30代男性",
                    stars: 4,
                    text: "服選びが苦手だったけど、提案されたスタイルを参考にしたら「雰囲気変わったね」って言われるようになりました。",
                    category: "ファッション"
                )
                reviewCard(
                    name: "A.Yさん",
                    age: "20代女性",
                    stars: 5,
                    text: "美容医療のカウンセリング前に整理できて、先生にスムーズに相談できました。質問メモが便利！",
                    category: "美容医療相談"
                )
            }
        }
        .padding(20)
        .background(Color.niauMuted.opacity(0.5))
    }

    private func reviewCard(name: String, age: String, stars: Int, text: String, category: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Color.niauAccentBg)
                        .frame(width: 36, height: 36)
                    Text(String(name.prefix(1)))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.niauAccent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(name) / \(age)")
                        .font(NIAUFont.captionMedium())
                    HStack(spacing: 2) {
                        ForEach(0..<5) { i in
                            Image(systemName: i < stars ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundColor(i < stars ? .orange : .niauBorder)
                        }
                    }
                }

                Spacer()

                Text(category)
                    .font(.system(size: 10, weight: .medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.niauAccentBg)
                    .foregroundColor(.niauAccent)
                    .clipShape(Capsule())
            }

            Text(text)
                .font(NIAUFont.caption())
                .foregroundColor(.niauForeground)
                .lineSpacing(4)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.niauBorder.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - How it works

    private var howItWorksSection: some View {
        VStack(spacing: 20) {
            HStack {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.niauAccent)
                Text("はじめての方へ")
                    .font(NIAUFont.heading3())
                Spacer()
            }

            VStack(spacing: 0) {
                stepRow(number: "1", title: "写真をアップロード", description: "お顔が写った写真を1枚選択", isLast: false)
                stepRow(number: "2", title: "なりたい印象を選ぶ", description: "清潔感、韓国系、モードなど", isLast: false)
                stepRow(number: "3", title: "AIが分析・提案", description: "プロに見せるメモ付きで結果表示", isLast: true)
            }
            .padding(16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
            )
        }
        .padding(20)
    }

    private func stepRow(number: String, title: String, description: String, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color.niauAccent)
                        .frame(width: 28, height: 28)
                    Text(number)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                if !isLast {
                    Rectangle()
                        .fill(Color.niauAccent.opacity(0.3))
                        .frame(width: 2, height: 24)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(NIAUFont.bodyMedium())
                Text(description)
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
            }
            .padding(.bottom, isLast ? 0 : 12)

            Spacer()
        }
    }

    // MARK: - Safety

    private var safetySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
                Text("安心・安全への取り組み")
                    .font(NIAUFont.bodyMedium())
            }

            VStack(spacing: 8) {
                safetyRow(icon: "lock.fill", text: "写真はAI分析のみに使用。サーバーに保存しません")
                safetyRow(icon: "hand.raised.fill", text: "医療判断や施術の推奨は一切行いません")
                safetyRow(icon: "person.fill.checkmark", text: "結果は参考情報です。最終判断はプロにご相談を")
            }
        }
        .padding(20)
        .background(Color.white)
    }

    private func safetyRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.niauAccent)
                .frame(width: 20)
                .padding(.top, 1)
            Text(text)
                .font(NIAUFont.caption())
                .foregroundColor(.niauMutedForeground)
                .lineSpacing(2)
        }
    }

    // MARK: - CTA

    private var ctaSection: some View {
        VStack(spacing: 16) {
            Text("まずは無料で診断してみませんか？")
                .font(NIAUFont.heading3())
                .multilineTextAlignment(.center)

            Text("所要時間：約1分")
                .font(NIAUFont.caption())
                .foregroundColor(.niauMutedForeground)

            Button {
                showDiagnose = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 14))
                    Text("無料で診断する")
                        .font(NIAUFont.bodyMedium())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.niauAccent)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(Color.niauAccentBg.opacity(0.5))
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: 8) {
            Text("NIAU")
                .font(.system(size: 16, weight: .bold))
                .tracking(2)
                .foregroundColor(.niauAccent)
            Text("© 2026 NIAU. All rights reserved.")
                .font(NIAUFont.tiny())
                .foregroundColor(.niauMutedForeground)
        }
        .padding(.vertical, 32)
    }
}
