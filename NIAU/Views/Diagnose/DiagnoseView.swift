import SwiftUI
import PhotosUI

struct DiagnoseView: View {
    @StateObject private var viewModel = DiagnoseViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showCamera = false

    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let mediumHaptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        VStack(spacing: 0) {
            // Progress Bar
            HStack(spacing: 6) {
                ForEach(0..<viewModel.totalSteps, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i <= viewModel.currentStep ? Color.niauAccent : Color.niauBorder)
                        .frame(height: 3)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            // Step Header
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.steps[viewModel.currentStep].title)
                    .font(NIAUFont.heading2())
                Text(viewModel.steps[viewModel.currentStep].subtitle)
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 16)

            // Content
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    switch viewModel.currentStep {
                    case 0: step0PhotoView
                    case 1: step1ImpressionView
                    case 2: step2DetailView
                    default: EmptyView()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }

            // Error
            if let error = viewModel.error {
                Text(error)
                    .font(NIAUFont.caption())
                    .foregroundColor(.red)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }

            // Navigation
            bottomNavigation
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
                        Text("戻る")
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
        .navigationDestination(isPresented: $viewModel.showResult) {
            if let result = viewModel.result {
                ResultView(result: result, originalImage: viewModel.selectedImage) {
                    viewModel.reset()
                    dismiss()
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPickerView { image in
                viewModel.setCameraImage(image)
            }
            .ignoresSafeArea()
        }
        .overlay {
            if viewModel.isAnalyzing {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .overlay {
                        NIAUCard {
                            NIAULoadingView(message: "AIが分析中...")
                                .frame(height: 160)
                        }
                        .padding(40)
                    }
            }
        }
    }

    // MARK: - Step 0: Photo

    private var step0PhotoView: some View {
        VStack(spacing: 24) {
            if let image = viewModel.selectedImage {
                // 選択済み: リッチなプレビュー
                VStack(spacing: 16) {
                    ZStack(alignment: .bottom) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(maxWidth: .infinity, maxHeight: 360)
                            .clipShape(RoundedRectangle(cornerRadius: 20))

                        // グラデーションオーバーレイ
                        LinearGradient(
                            colors: [.clear, .clear, .black.opacity(0.4)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                        // 下部のステータス
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.green)
                                Text("写真を選択済み")
                                    .font(NIAUFont.captionMedium())
                                    .foregroundColor(.white)
                            }

                            Spacer()

                            Button {
                                lightHaptic.impactOccurred()
                                viewModel.clearImage()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.system(size: 11))
                                    Text("変更")
                                        .font(NIAUFont.captionMedium())
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(16)
                    }
                }
            } else {
                // 未選択: 2カード横並び
                VStack(spacing: 16) {
                    // メインメッセージ
                    VStack(spacing: 6) {
                        Image(systemName: "face.smiling")
                            .font(.system(size: 36))
                            .foregroundColor(.niauAccent.opacity(0.5))
                        Text("お顔が写った写真を\n1枚選んでください")
                            .font(NIAUFont.caption())
                            .foregroundColor(.niauMutedForeground)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    }
                    .padding(.top, 8)

                    // 2カード横並び
                    HStack(spacing: 12) {
                        // ライブラリ
                        PhotosPicker(selection: $viewModel.selectedPhoto, matching: .images) {
                            VStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Color.niauAccent.opacity(0.1))
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 26))
                                        .foregroundColor(.niauAccent)
                                }

                                VStack(spacing: 4) {
                                    Text("ライブラリ")
                                        .font(NIAUFont.bodyMedium())
                                        .foregroundColor(.niauForeground)
                                    Text("アルバムから選択")
                                        .font(NIAUFont.tiny())
                                        .foregroundColor(.niauMutedForeground)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 28)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.niauAccent.opacity(0.3), lineWidth: 1.5)
                            )
                            .shadow(color: .niauAccent.opacity(0.08), radius: 8, y: 4)
                        }

                        // カメラ
                        Button {
                            lightHaptic.impactOccurred()
                            showCamera = true
                        } label: {
                            VStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Color(red: 0.55, green: 0.75, blue: 0.85).opacity(0.15))
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 26))
                                        .foregroundColor(Color(red: 0.55, green: 0.75, blue: 0.85))
                                }

                                VStack(spacing: 4) {
                                    Text("カメラ")
                                        .font(NIAUFont.bodyMedium())
                                        .foregroundColor(.niauForeground)
                                    Text("その場で撮影")
                                        .font(NIAUFont.tiny())
                                        .foregroundColor(.niauMutedForeground)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 28)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.niauBorder, lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
                        }
                    }

                    // Tips
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.orange)
                        Text("正面から、顔全体が写っている写真がおすすめです")
                            .font(NIAUFont.tiny())
                            .foregroundColor(.niauMutedForeground)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Gender Selection
            VStack(alignment: .leading, spacing: 10) {
                Text("表現したい雰囲気")
                    .font(NIAUFont.captionMedium())

                HStack(spacing: 0) {
                    ForEach(Gender.allCases, id: \.self) { gender in
                        Button {
                            lightHaptic.impactOccurred()
                            viewModel.input.gender = gender
                        } label: {
                            Text(gender.label)
                                .font(NIAUFont.captionMedium())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(viewModel.input.gender == gender ? Color.niauAccent : Color.white)
                                .foregroundColor(viewModel.input.gender == gender ? .white : .niauForeground)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.niauBorder, lineWidth: 1)
                )
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Step 1: Impression

    private var step1ImpressionView: some View {
        VStack(alignment: .leading, spacing: 28) {
            // Impression
            VStack(alignment: .leading, spacing: 8) {
                Text("なりたい印象")
                    .font(NIAUFont.captionMedium())
                Text("複数選択できます")
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)

                FlowLayout(spacing: 8) {
                    ForEach(Impression.allCases) { impression in
                        TagButton(
                            label: impression.label,
                            isSelected: viewModel.input.impressions.contains(impression)
                        ) {
                            lightHaptic.impactOccurred()
                            viewModel.toggleImpression(impression)
                        }
                    }
                }
            }

            // Category
            VStack(alignment: .leading, spacing: 8) {
                Text("相談カテゴリ")
                    .font(NIAUFont.captionMedium())
                Text("複数選択できます")
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)

                FlowLayout(spacing: 8) {
                    ForEach(ConsultCategory.allCases) { category in
                        TagButton(
                            label: category.label,
                            isSelected: viewModel.input.categories.contains(category)
                        ) {
                            lightHaptic.impactOccurred()
                            viewModel.toggleCategory(category)
                        }
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Step 2: Detail

    private var step2DetailView: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("悩み・変えたいポイント")
                    .font(NIAUFont.captionMedium())
                Text("任意です。具体的に書くほど精度が上がります")
                    .font(NIAUFont.tiny())
                    .foregroundColor(.niauMutedForeground)

                TextEditor(text: $viewModel.input.freeText)
                    .font(NIAUFont.body())
                    .frame(minHeight: 140)
                    .padding(12)
                    .scrollContentBackground(.hidden)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.niauBorder, lineWidth: 1)
                    )
                    .overlay(alignment: .topLeading) {
                        if viewModel.input.freeText.isEmpty {
                            Text("例：丸顔が気になる、服を選ぶのが苦手、垢抜けたい...")
                                .font(NIAUFont.body())
                                .foregroundColor(.niauMutedForeground.opacity(0.5))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 20)
                                .allowsHitTesting(false)
                        }
                    }
            }

            if viewModel.input.categories.contains(.beautyMedical) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                        .foregroundColor(.niauAccent)
                        .padding(.top, 2)
                    Text("美容医療の相談準備機能は、カウンセリング前の情報整理を目的としています。医療上の判断や施術の推奨は行いません。最終判断は必ず医師にご相談ください。")
                        .font(NIAUFont.tiny())
                        .foregroundColor(.niauMutedForeground)
                        .lineSpacing(3)
                }
                .padding(14)
                .background(Color.niauAccentBg.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Bottom Navigation

    private var bottomNavigation: some View {
        HStack {
            if viewModel.currentStep > 0 {
                Button {
                    mediumHaptic.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.previousStep()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                        Text("戻る")
                            .font(NIAUFont.captionMedium())
                    }
                    .foregroundColor(.niauMutedForeground)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                }
            }

            Spacer()

            if viewModel.currentStep < viewModel.totalSteps - 1 {
                Button {
                    mediumHaptic.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.nextStep()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text("次へ")
                            .font(NIAUFont.captionMedium())
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(viewModel.canProceed ? Color.niauAccent : Color.niauBorder)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
                .disabled(!viewModel.canProceed)
            } else {
                Button {
                    Task { await viewModel.submit() }
                } label: {
                    HStack(spacing: 6) {
                        Text("診断する")
                            .font(NIAUFont.captionMedium())
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(Color.niauAccent)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(alignment: .top) {
            Divider().foregroundColor(.niauBorder.opacity(0.4))
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}

// MARK: - Camera Picker

struct CameraPickerView: UIViewControllerRepresentable {
    let onImagePicked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPickerView

        init(_ parent: CameraPickerView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
