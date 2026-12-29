import SwiftUI

/// Continues the system launch screen, with the same lens at the same place, then brings it to life.
struct SplashView: View {
    private static let glow = Color(red: 0.30, green: 0.90, blue: 0.85)

    @State private var isPulsing = false

    var body: some View {
        ZStack {
            Color("LaunchBackground")
            RadialGradient(
                colors: [Self.glow.opacity(0.3), Self.glow.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 260
            )
            .scaleEffect(isPulsing ? 1.15 : 0.9)
            Image("LaunchLens")
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
                .scaleEffect(isPulsing ? 1.04 : 1)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) { isPulsing = true }
        }
    }
}
