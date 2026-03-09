import SwiftUI

@main
struct NIAUApp: App {
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .opacity(showSplash ? 0 : 1)

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showSplash)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    showSplash = false
                }
            }
        }
    }
}

// MARK: - Splash Screen

struct SplashView: View {
    @State private var logoOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.8

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.niauAccentBg, Color.niauBackground],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("NIAU")
                    .font(.system(size: 48, weight: .bold, design: .default))
                    .tracking(8)
                    .foregroundColor(.niauAccent)
                    .opacity(logoOpacity)
                    .scaleEffect(logoScale)

                Text("あなたに似合うを、AIで見つける")
                    .font(NIAUFont.caption())
                    .foregroundColor(.niauMutedForeground)
                    .opacity(subtitleOpacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                logoOpacity = 1
                logoScale = 1
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.5)) {
                subtitleOpacity = 1
            }
        }
    }
}
