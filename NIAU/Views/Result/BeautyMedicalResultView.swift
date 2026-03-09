import SwiftUI

struct BeautyMedicalResultView: View {
    let result: BeautyMedicalResult
    @State private var copiedMemo = false

    var body: some View {
        VStack(spacing: 16) {
            // Concern Summary
            NIAUCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "悩みの整理", icon: "list.clipboard")
                    Text(result.concernSummary)
                        .font(NIAUFont.body())
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Checkpoints
            NIAUCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(
                        title: "相談時に確認すべきポイント",
                        subtitle: "カウンセリングで医師に確認しましょう",
                        icon: "checkmark.circle"
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(result.checkpoints.enumerated()), id: \.offset) { index, cp in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .font(NIAUFont.tiny())
                                    .fontWeight(.medium)
                                    .foregroundColor(.niauAccent)
                                    .frame(width: 20, height: 20)
                                    .background(Color.niauAccentBg)
                                    .clipShape(Circle())

                                Text(cp)
                                    .font(NIAUFont.body())
                                    .lineSpacing(3)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // General Options
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "一般的な選択肢")

                Text("以下は一般的な情報であり、施術の推奨ではありません")
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)

                ForEach(result.generalOptions) { option in
                    NIAUCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(option.name)
                                .font(NIAUFont.heading3())

                            Text(option.description)
                                .font(NIAUFont.caption())
                                .foregroundColor(.niauMutedForeground)
                                .lineSpacing(3)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("検討すべき観点")
                                    .font(NIAUFont.label())
                                    .foregroundColor(.niauMutedForeground)
                                FlowLayout(spacing: 6) {
                                    ForEach(option.considerations, id: \.self) { c in
                                        NIAUBadge(text: c, style: .outline)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }

            // Risk Considerations
            NIAUCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "リスク・ダウンタイムの確認観点", icon: "exclamationmark.triangle")

                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(result.riskConsiderations, id: \.self) { risk in
                            HStack(alignment: .top, spacing: 8) {
                                Text("—")
                                    .foregroundColor(.niauBorder)
                                Text(risk)
                                    .font(NIAUFont.caption())
                                    .foregroundColor(.niauMutedForeground)
                                    .lineSpacing(3)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Consultation Memo
            NIAUCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        SectionHeader(
                            title: "医師に見せる相談メモ",
                            subtitle: "カウンセリング時にそのまま見せられます",
                            icon: "text.bubble"
                        )
                        Spacer()
                        CopyButton(text: result.consultationMemo, copied: $copiedMemo)
                    }

                    Text(result.consultationMemo)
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

            // Disclaimer
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "checkmark.shield")
                    .font(.system(size: 16))
                    .foregroundColor(.niauMutedForeground)
                    .padding(.top, 2)

                Text(result.disclaimer.isEmpty
                     ? "この内容は一般的な情報整理を目的としたものであり、医療上の判断や施術推奨を行うものではありません。最終判断は必ず医師へご相談ください。"
                     : result.disclaimer)
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)
                    .lineSpacing(3)
            }
            .padding(16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
            )
        }
    }
}
