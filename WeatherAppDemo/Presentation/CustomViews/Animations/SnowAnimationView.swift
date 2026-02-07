import SwiftUI

struct Snowflake: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: Double
    var opacity: Double
    var wobble: CGFloat
    var wobbleSpeed: Double
    var rotation: Double
}

struct SnowAnimationView: View {
    let intensity: SnowIntensity

    @State private var flakes: [Snowflake] = []
    @State private var time: Double = 0
    @State private var animationTimer: Timer?

    enum SnowIntensity {
        case light, moderate, heavy

        var flakeCount: Int {
            switch self {
            case .light: return 40
            case .moderate: return 80
            case .heavy: return 150
            }
        }
    }

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                for flake in flakes {
                    let xOffset = sin(time * flake.wobbleSpeed + Double(flake.wobble)) * 20

                    context.opacity = flake.opacity
                    context.drawLayer { ctx in
                        let center = CGPoint(x: flake.x + CGFloat(xOffset), y: flake.y)

                        let rect = CGRect(
                            x: center.x - flake.size / 2,
                            y: center.y - flake.size / 2,
                            width: flake.size,
                            height: flake.size
                        )

                        ctx.fill(
                            Circle().path(in: rect),
                            with: .color(.white)
                        )

                        if flake.size > 3 {
                            let glowRect = CGRect(
                                x: center.x - flake.size,
                                y: center.y - flake.size,
                                width: flake.size * 2,
                                height: flake.size * 2
                            )
                            ctx.opacity = flake.opacity * 0.3
                            ctx.fill(
                                Circle().path(in: glowRect),
                                with: .color(.white)
                            )
                        }
                    }
                }
            }
            .onAppear {
                initializeFlakes(in: geometry.size)
                startAnimation(in: geometry.size)
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
        .allowsHitTesting(false)
    }

    private func initializeFlakes(in size: CGSize) {
        flakes = (0..<intensity.flakeCount).map { _ in
            createFlake(in: size, randomY: true)
        }
    }

    private func createFlake(in size: CGSize, randomY: Bool) -> Snowflake {
        Snowflake(
            x: CGFloat.random(in: 0...size.width),
            y: randomY ? CGFloat.random(in: -50...size.height) : CGFloat.random(in: -100...(-10)),
            size: CGFloat.random(in: 2...6),
            speed: Double.random(in: 0.5...2.5),
            opacity: Double.random(in: 0.3...0.9),
            wobble: CGFloat.random(in: 0...(.pi * 2)),
            wobbleSpeed: Double.random(in: 0.5...2.0),
            rotation: Double.random(in: 0...360)
        )
    }

    private func startAnimation(in size: CGSize) {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { _ in
            time += 0.016

            for i in flakes.indices {
                flakes[i].y += CGFloat(flakes[i].speed)
                flakes[i].rotation += flakes[i].speed * 2

                if flakes[i].y > size.height + 20 {
                    flakes[i] = createFlake(in: size, randomY: false)
                }
            }
        }
    }
}
