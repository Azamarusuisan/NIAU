import SwiftUI

struct FashionHairResultView: View {
    let result: FashionHairResult
    @State private var copiedMemo = false

    var body: some View {
        VStack(spacing: 24) {
            // Fashion Proposals
            if !result.fashionProposals.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "似合うファッション", icon: "tshirt")

                    ForEach(Array(result.fashionProposals.enumerated()), id: \.offset) { index, proposal in
                        NIAUCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 8) {
                                    Text(String(format: "%02d", index + 1))
                                        .font(NIAUFont.label())
                                        .foregroundColor(.niauAccent)
                                    Text(proposal.title)
                                        .font(NIAUFont.heading3())
                                }

                                Text(proposal.description)
                                    .font(NIAUFont.caption())
                                    .foregroundColor(.niauMutedForeground)
                                    .lineSpacing(3)

                                VStack(alignment: .leading, spacing: 6) {
                                    Text("おすすめアイテム")
                                        .font(NIAUFont.label())
                                        .foregroundColor(.niauMutedForeground)
                                    FlowLayout(spacing: 6) {
                                        ForEach(proposal.keyItems, id: \.self) { item in
                                            NIAUBadge(text: item, style: .accent)
                                        }
                                    }
                                }

                                if !proposal.avoidItems.isEmpty {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("避けた方がよいもの")
                                            .font(NIAUFont.label())
                                            .foregroundColor(.niauMutedForeground)
                                        FlowLayout(spacing: 6) {
                                            ForEach(proposal.avoidItems, id: \.self) { item in
                                                NIAUBadge(text: item, style: .outline)
                                            }
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }

            // Hairstyle Proposals
            if !result.hairstyleProposals.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "似合うヘアスタイル", icon: "scissors")

                    ForEach(Array(result.hairstyleProposals.enumerated()), id: \.offset) { index, proposal in
                        NIAUCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 8) {
                                    Text(String(format: "%02d", index + 1))
                                        .font(NIAUFont.label())
                                        .foregroundColor(.niauAccent)
                                    Text(proposal.title)
                                        .font(NIAUFont.heading3())
                                }

                                Text(proposal.description)
                                    .font(NIAUFont.caption())
                                    .foregroundColor(.niauMutedForeground)
                                    .lineSpacing(3)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("スタイリング方法")
                                        .font(NIAUFont.label())
                                        .foregroundColor(.niauMutedForeground)
                                    Text(proposal.styling)
                                        .font(NIAUFont.body())
                                        .lineSpacing(3)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("美容師へのオーダー方法")
                                        .font(NIAUFont.label())
                                        .foregroundColor(.niauAccent)
                                    Text(proposal.orderTip)
                                        .font(NIAUFont.body())
                                        .lineSpacing(3)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.niauAccentBg.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }

            // Avoid Directions
            if !result.avoidDirections.isEmpty {
                NIAUCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "避けた方がよい方向性", icon: "exclamationmark.triangle")

                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(result.avoidDirections, id: \.self) { dir in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("—")
                                        .foregroundColor(.niauBorder)
                                    Text(dir)
                                        .font(NIAUFont.caption())
                                        .foregroundColor(.niauMutedForeground)
                                        .lineSpacing(3)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // Styling Advice
            if !result.stylingAdvices.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "スタイリングアドバイス")

                    ForEach(result.stylingAdvices) { advice in
                        NIAUCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(advice.category)
                                    .font(NIAUFont.label())
                                    .foregroundColor(.niauAccent)
                                Text(advice.advice)
                                    .font(NIAUFont.body())
                                    .lineSpacing(3)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }

            // Professional Memo
            if !result.memoForProfessional.isEmpty {
                NIAUCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            SectionHeader(
                                title: "プロに見せるメモ",
                                subtitle: "美容師やショップ店員にそのまま見せられます",
                                icon: "text.bubble"
                            )
                            Spacer()
                            CopyButton(text: result.memoForProfessional, copied: $copiedMemo)
                        }

                        Text(result.memoForProfessional)
                            .font(NIAUFont.body())
                            .lineSpacing(4)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
                            )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color.niauAccentBg.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}
