import SwiftUI

struct RainDrop: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var speed: Double
    var opacity: Double
    var length: CGFloat
    var thickness: CGFloat
}

struct RainAnimationView: View {
    let intensity: RainIntensity

    @State private var drops: [RainDrop] = []
    @State private var animationTimer: Timer?

    enum RainIntensity {
        case light, moderate, heavy

        var dropCount: Int {
            switch self {
            case .light: return 60
            case .moderate: return 120
            case .heavy: return 200
            }
        }

        var speedRange: ClosedRange<Double> {
            switch self {
            case .light: return 4...7
            case .moderate: return 6...10
            case .heavy: return 8...14
            }
        }
    }

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                for drop in drops {
                    let startPoint = CGPoint(x: drop.x, y: drop.y)
                    let endPoint = CGPoint(x: drop.x - 2, y: drop.y + drop.length)

                    var path = Path()
                    path.move(to: startPoint)
                    path.addLine(to: endPoint)

                    context.opacity = drop.opacity
                    context.stroke(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [
                                .white.opacity(0.6),
                                .white.opacity(0.1)
                            ]),
                            startPoint: startPoint,
                            endPoint: endPoint
                        ),
                        lineWidth: drop.thickness
                    )
                }
            }
            .onAppear {
                initializeDrops(in: geometry.size)
                startAnimation(in: geometry.size)
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
        .allowsHitTesting(false)
    }

    private func initializeDrops(in size: CGSize) {
        drops = (0..<intensity.dropCount).map { _ in
            createDrop(in: size, randomY: true)
        }
    }

    private func createDrop(in size: CGSize, randomY: Bool) -> RainDrop {
        RainDrop(
            x: CGFloat.random(in: -20...size.width + 20),
            y: randomY ? CGFloat.random(in: -100...size.height) : CGFloat.random(in: -200...(-10)),
            speed: Double.random(in: intensity.speedRange),
            opacity: Double.random(in: 0.1...0.5),
            length: CGFloat.random(in: 15...35),
            thickness: CGFloat.random(in: 0.5...1.5)
        )
    }

    private func startAnimation(in size: CGSize) {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { _ in
            for i in drops.indices {
                drops[i].y += CGFloat(drops[i].speed)
                drops[i].x -= CGFloat(drops[i].speed * 0.15)

                if drops[i].y > size.height + 50 {
                    drops[i] = createDrop(in: size, randomY: false)
                }
            }
        }
    }
}
