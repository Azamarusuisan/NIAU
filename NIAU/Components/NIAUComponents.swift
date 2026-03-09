import SwiftUI

// MARK: - Tag Button (for impression/category selection)

struct TagButton: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(NIAUFont.captionMedium())
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color.niauAccent : Color.white)
                .foregroundColor(isSelected ? .white : .niauForeground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color.niauAccent : Color.niauBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Badge

struct NIAUBadge: View {
    let text: String
    var style: Style = .default

    enum Style {
        case `default`, accent, outline
    }

    var body: some View {
        Text(text)
            .font(NIAUFont.tiny())
            .fontWeight(.medium)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(style == .outline ? Color.niauBorder : .clear, lineWidth: 1)
            )
    }

    private var backgroundColor: Color {
        switch style {
        case .default: return .niauMuted
        case .accent: return .niauAccentBg
        case .outline: return .clear
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .default: return .niauMutedForeground
        case .accent: return .niauAccent
        case .outline: return .niauMutedForeground
        }
    }
}

// MARK: - Card

struct NIAUCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.niauBorder.opacity(0.6), lineWidth: 1)
            )
    }
}

// MARK: - Primary Button

struct NIAUButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                }
                Text(title)
                    .font(NIAUFont.bodyMedium())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.niauAccent)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(isLoading)
        .buttonStyle(.plain)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var subtitle: String?
    var icon: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(.niauAccent)
                }
                Text(title)
                    .font(NIAUFont.heading3())
                    .foregroundColor(.niauForeground)
            }
            if let subtitle {
                Text(subtitle)
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
            }
        }
    }
}

// MARK: - Loading View

struct NIAULoadingView: View {
    let message: String

    var body: some View {
        VStack(spacing: 24) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.niauAccent)

            VStack(spacing: 4) {
                Text(message)
                    .font(NIAUFont.bodyMedium())
                    .foregroundColor(.niauForeground)
                Text("少々お待ちください")
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.niauBorder)

            VStack(spacing: 6) {
                Text(title)
                    .font(NIAUFont.heading3())
                Text(message)
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
                    .multilineTextAlignment(.center)
            }

            if let buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(NIAUFont.captionMedium())
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.niauAccent)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Copy Button

struct CopyButton: View {
    let text: String
    @Binding var copied: Bool

    var body: some View {
        Button {
            UIPasteboard.general.string = text
            copied = true
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                copied = false
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 12))
                Text(copied ? "コピー済み" : "コピー")
                    .font(NIAUFont.tiny())
            }
            .foregroundColor(copied ? .green : .niauAccent)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(copied ? Color.green.opacity(0.1) : Color.niauAccentBg)
            .clipShape(Capsule())
        }
        .animation(.easeInOut(duration: 0.2), value: copied)
    }
}

