import SwiftUI

struct ImpressionSummaryView: View {
    let current: CurrentImpressionSummary
    let gap: ImpressionGap

    var body: some View {
        VStack(spacing: 16) {
            // Current Impression
            NIAUCard {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: "あなたの印象", icon: "sparkles")

                    Text(current.overall)
                        .font(NIAUFont.body())
                        .lineSpacing(4)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("特徴")
                            .font(NIAUFont.label())
                            .foregroundColor(.niauMutedForeground)
                        FlowLayout(spacing: 6) {
                            ForEach(current.features, id: \.self) { feature in
                                NIAUBadge(text: feature, style: .accent)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("あなたの魅力")
                            .font(NIAUFont.label())
                            .foregroundColor(.niauMutedForeground)
                        FlowLayout(spacing: 6) {
                            ForEach(current.strengths, id: \.self) { strength in
                                NIAUBadge(text: strength)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Gap Analysis
            NIAUCard {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: "印象ギャップ分析")

                    HStack(spacing: 10) {
                        Text(gap.current)
                            .font(NIAUFont.captionMedium())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.niauMuted)
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 12))
                            .foregroundColor(.niauAccent)

                        Text(gap.desired)
                            .font(NIAUFont.captionMedium())
                            .foregroundColor(.niauAccent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.niauAccentBg)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Text(gap.gap)
                        .font(NIAUFont.caption())
                        .foregroundColor(.niauMutedForeground)
                        .lineSpacing(3)

                    Text(gap.advice)
                        .font(NIAUFont.body())
                        .lineSpacing(4)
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
