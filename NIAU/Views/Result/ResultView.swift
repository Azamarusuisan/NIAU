import SwiftUI

struct ResultView: View {
    let result: AnalyzeResponse
    let originalImage: UIImage?
    let onReset: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showTransform = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 8) {
                    Text("DIAGNOSIS RESULT")
                        .font(NIAUFont.overline())
                        .tracking(4)
                        .foregroundColor(.niauAccent)
                    Text("あなたの診断結果")
                        .font(NIAUFont.heading1())
                }
                .padding(.top, 12)

                // Impression Summary
                if let impression = result.fashionHair?.currentImpression ?? result.beautyMedical?.currentImpression,
                   let gap = result.fashionHair?.impressionGap ?? result.beautyMedical?.impressionGap {
                    ImpressionSummaryView(current: impression, gap: gap)
                }

                // Fashion & Hair
                if let fashionHair = result.fashionHair {
                    FashionHairResultView(result: fashionHair)
                }

                // Beauty Medical
                if let beautyMedical = result.beautyMedical {
                    VStack(spacing: 0) {
                        Divider()
                            .foregroundColor(.niauBorder.opacity(0.4))
                            .padding(.bottom, 24)

                        SectionHeader(title: "美容医療の相談準備", icon: "cross.case")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 16)

                        BeautyMedicalResultView(result: beautyMedical)
                    }
                }

                // Style Transform Button
                if let fashionHair = result.fashionHair, let image = originalImage {
                    Button {
                        showTransform = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "wand.and.stars")
                                .font(.system(size: 18))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("スタイルを試す")
                                    .font(NIAUFont.bodyMedium())
                                Text("AIであなたの写真にスタイルを適用")
                                    .font(NIAUFont.tiny())
                                    .opacity(0.8)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(
                            LinearGradient(
                                colors: [Color.niauAccent, Color.niauAccent.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .navigationDestination(isPresented: $showTransform) {
                        StyleTransformView(
                            viewModel: TransformViewModel(
                                originalImage: image,
                                fashionHairResult: fashionHair
                            )
                        )
                    }
                }

                // Actions
                VStack(spacing: 12) {
                    Button {
                        onReset()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 14))
                            Text("もう一度診断する")
                                .font(NIAUFont.captionMedium())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .foregroundColor(.niauForeground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.niauBorder, lineWidth: 1)
                        )
                    }

                    Button {
                        shareResult()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14))
                            Text("結果をシェア")
                                .font(NIAUFont.captionMedium())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.niauMuted)
                        .foregroundColor(.niauForeground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.top, 8)

                // Footer
                Text("© 2026 NIAU. All rights reserved.")
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.niauBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .medium))
                        Text("診断に戻る")
                            .font(NIAUFont.caption())
                    }
                    .foregroundColor(.niauMutedForeground)
                }
            }
            ToolbarItem(placement: .principal) {
                Text("NIAU")
                    .font(.system(size: 18, weight: .semibold))
            }
        }
    }

    private func shareResult() {
        let text = "NIAUでAIパーソナルスタイリング診断をしました！"
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}
