import SwiftUI

struct StyleTransformView: View {
    @StateObject var viewModel: TransformViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showBeforeAfter = false
    @State private var sliderPosition: CGFloat = 0.5

    var body: some View {
        VStack(spacing: 0) {
            // Image Area
            imageSection
                .frame(maxHeight: UIScreen.main.bounds.height * 0.5)

            // Controls
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Category Tabs
                    categoryTabs

                    // Options
                    optionsList

                    // Error
                    if let error = viewModel.error {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                            Text(error)
                                .font(NIAUFont.caption())
                                .foregroundColor(.orange)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(20)
            }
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
                        Text("結果に戻る")
                            .font(NIAUFont.caption())
                    }
                    .foregroundColor(.niauMutedForeground)
                }
            }
            ToolbarItem(placement: .principal) {
                Text("スタイル変換")
                    .font(.system(size: 16, weight: .semibold))
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.selectedResult != nil {
                    Button {
                        saveImage()
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                            .font(.system(size: 14))
                            .foregroundColor(.niauAccent)
                    }
                }
            }
        }
    }

    // MARK: - Image Section

    @ViewBuilder
    private var imageSection: some View {
        ZStack {
            Color.black

            if let result = viewModel.selectedResult {
                if showBeforeAfter {
                    // Before/After スライダー
                    beforeAfterView(original: viewModel.originalImage, transformed: result.image)
                } else {
                    // 変換後画像
                    Image(uiImage: result.image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .transition(.opacity)
                }
            } else {
                // 元の画像
                Image(uiImage: viewModel.originalImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }

            // ローディングオーバーレイ
            if viewModel.isGenerating {
                Color.black.opacity(0.5)
                VStack(spacing: 16) {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.3)
                    Text("AIがスタイルを生成中...")
                        .font(NIAUFont.captionMedium())
                        .foregroundColor(.white)
                    Text("10〜20秒ほどかかります")
                        .font(NIAUFont.tiny())
                        .foregroundColor(.white.opacity(0.7))
                }
            }

            // 下部コントロール
            if viewModel.selectedResult != nil && !viewModel.isGenerating {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        // Before/After切り替え
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showBeforeAfter.toggle()
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: showBeforeAfter ? "photo.stack" : "arrow.left.arrow.right")
                                    .font(.system(size: 11))
                                Text(showBeforeAfter ? "After" : "比較")
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                        }

                        Spacer()

                        // ラベル
                        Text(viewModel.selectedResult?.option.title ?? "")
                            .font(.system(size: 12, weight: .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                    .padding(16)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 0))
    }

    // MARK: - Before/After View

    private func beforeAfterView(original: UIImage, transformed: UIImage) -> some View {
        GeometryReader { geo in
            ZStack {
                // After (full)
                Image(uiImage: transformed)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)

                // Before (clipped)
                Image(uiImage: original)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipShape(
                        HorizontalClip(position: sliderPosition)
                    )

                // Slider line
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 2)
                    .position(x: geo.size.width * sliderPosition, y: geo.size.height / 2)
                    .shadow(color: .black.opacity(0.3), radius: 2)

                // Slider handle
                Circle()
                    .fill(Color.white)
                    .frame(width: 36, height: 36)
                    .shadow(color: .black.opacity(0.3), radius: 4)
                    .overlay {
                        HStack(spacing: 2) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 8, weight: .bold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 8, weight: .bold))
                        }
                        .foregroundColor(.niauMutedForeground)
                    }
                    .position(x: geo.size.width * sliderPosition, y: geo.size.height / 2)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                sliderPosition = min(max(value.location.x / geo.size.width, 0.05), 0.95)
                            }
                    )

                // Labels
                VStack {
                    HStack {
                        Text("BEFORE")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .padding(12)

                        Spacer()

                        Text("AFTER")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .padding(12)
                    }
                    Spacer()
                }
            }
        }
    }

    // MARK: - Category Tabs

    private var categoryTabs: some View {
        HStack(spacing: 0) {
            ForEach(TransformCategory.allCases) { category in
                let count = viewModel.options.filter { $0.category == category }.count
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectedCategory = category
                    }
                } label: {
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            Image(systemName: category.icon)
                                .font(.system(size: 12))
                            Text(category.label)
                                .font(NIAUFont.captionMedium())
                        }
                        .foregroundColor(viewModel.selectedCategory == category ? .niauAccent : .niauMutedForeground)

                        // Indicator
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(viewModel.selectedCategory == category ? Color.niauAccent : Color.clear)
                            .frame(height: 3)
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(count == 0)
                .opacity(count == 0 ? 0.4 : 1)
            }
        }
    }

    // MARK: - Options List

    private var optionsList: some View {
        VStack(spacing: 10) {
            ForEach(viewModel.filteredOptions) { option in
                let isGenerated = viewModel.results.contains { $0.option.id == option.id }
                let isGenerating = viewModel.generatingOptionId == option.id
                let isSelected = viewModel.selectedResult?.option.id == option.id

                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    Task { await viewModel.generate(option: option) }
                } label: {
                    HStack(spacing: 14) {
                        // サムネイル / ステータス
                        ZStack {
                            if let result = viewModel.results.first(where: { $0.option.id == option.id }) {
                                Image(uiImage: result.image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            } else if isGenerating {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.niauMuted)
                                    .frame(width: 56, height: 56)
                                    .overlay {
                                        ProgressView()
                                            .scaleEffect(0.7)
                                            .tint(.niauAccent)
                                    }
                            } else {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.niauAccentBg)
                                    .frame(width: 56, height: 56)
                                    .overlay {
                                        Image(systemName: "wand.and.stars")
                                            .font(.system(size: 20))
                                            .foregroundColor(.niauAccent.opacity(0.5))
                                    }
                            }
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(option.title)
                                .font(NIAUFont.bodyMedium())
                                .foregroundColor(.niauForeground)

                            if isGenerated {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.green)
                                    Text("生成済み — タップで表示")
                                        .font(NIAUFont.tiny())
                                        .foregroundColor(.niauMutedForeground)
                                }
                            } else if isGenerating {
                                Text("生成中...")
                                    .font(NIAUFont.tiny())
                                    .foregroundColor(.niauAccent)
                            } else {
                                Text("タップしてAIで変換")
                                    .font(NIAUFont.tiny())
                                    .foregroundColor(.niauMutedForeground)
                            }
                        }

                        Spacer()

                        if !isGenerated && !isGenerating {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(.niauBorder)
                        }
                    }
                    .padding(12)
                    .background(isSelected ? Color.niauAccentBg : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? Color.niauAccent.opacity(0.4) : Color.niauBorder.opacity(0.6), lineWidth: isSelected ? 1.5 : 1)
                    )
                }
                .disabled(isGenerating)
            }

            if viewModel.filteredOptions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 24))
                        .foregroundColor(.niauBorder)
                    Text("この カテゴリの提案はありません")
                        .font(NIAUFont.caption())
                        .foregroundColor(.niauMutedForeground)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            }
        }
    }

    // MARK: - Save

    private func saveImage() {
        guard let result = viewModel.selectedResult else { return }
        UIImageWriteToSavedPhotosAlbum(result.image, nil, nil, nil)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - Horizontal Clip Shape

struct HorizontalClip: Shape {
    var position: CGFloat

    var animatableData: CGFloat {
        get { position }
        set { position = newValue }
    }

    func path(in rect: CGRect) -> Path {
        Path(CGRect(x: 0, y: 0, width: rect.width * position, height: rect.height))
    }
}
