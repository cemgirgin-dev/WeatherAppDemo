import SwiftUI

struct Star: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let brightness: Double
    let twinkleSpeed: Double
    let twinklePhase: Double
}

struct StarryNightView: View {
    @State private var stars: [Star] = []
    @State private var time: Double = 0
    @State private var moonGlow: CGFloat = 1.0
    @State private var animationTimer: Timer?

    let showMoon: Bool

    init(showMoon: Bool = true) {
        self.showMoon = showMoon
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Stars
                Canvas { context, size in
                    for star in stars {
                        let twinkle = (1.0 + sin(time * star.twinkleSpeed + star.twinklePhase)) / 2.0
                        let opacity = star.brightness * (0.4 + twinkle * 0.6)

                        let center = CGPoint(x: star.x, y: star.y)

                        // Star glow
                        let glowRect = CGRect(
                            x: center.x - star.size * 2,
                            y: center.y - star.size * 2,
                            width: star.size * 4,
                            height: star.size * 4
                        )
                        context.opacity = opacity * 0.3
                        context.fill(Circle().path(in: glowRect), with: .color(.white))

                        // Star core
                        let coreRect = CGRect(
                            x: center.x - star.size / 2,
                            y: center.y - star.size / 2,
                            width: star.size,
                            height: star.size
                        )
                        context.opacity = opacity
                        context.fill(Circle().path(in: coreRect), with: .color(.white))
                    }
                }

                // Moon
                if showMoon {
                    ZStack {
                        // Moon glow
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.white.opacity(0.15),
                                        Color.white.opacity(0.05),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 25,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 160, height: 160)
                            .scaleEffect(moonGlow)

                        // Moon body
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(red: 0.95, green: 0.95, blue: 0.88),
                                        Color(red: 0.85, green: 0.85, blue: 0.78)
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 25
                                )
                            )
                            .frame(width: 50, height: 50)

                        // Crescent shadow
                        Circle()
                            .fill(Color(red: 0.08, green: 0.08, blue: 0.2).opacity(0.8))
                            .frame(width: 42, height: 42)
                            .offset(x: 12, y: -5)
                    }
                    .position(x: geometry.size.width * 0.8, y: geometry.size.height * 0.1)
                }
            }
            .onAppear {
                generateStars(in: geometry.size)
                startTwinkling()
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                    moonGlow = 1.1
                }
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
        .allowsHitTesting(false)
    }

    private func generateStars(in size: CGSize) {
        stars = (0..<80).map { _ in
            Star(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height * 0.6),
                size: CGFloat.random(in: 1...3),
                brightness: Double.random(in: 0.3...1.0),
                twinkleSpeed: Double.random(in: 1...4),
                twinklePhase: Double.random(in: 0...(.pi * 2))
            )
        }
    }

    private func startTwinkling() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { _ in
            time += 0.033
        }
    }
}
