import SwiftUI

struct CloudShape: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat
    var opacity: Double
    var speed: CGFloat
}

struct CloudAnimationView: View {
    let density: CloudDensity

    @State private var clouds: [CloudShape] = []
    @State private var animationTimer: Timer?

    enum CloudDensity {
        case few, scattered, overcast

        var cloudCount: Int {
            switch self {
            case .few: return 4
            case .scattered: return 7
            case .overcast: return 12
            }
        }

        var opacityRange: ClosedRange<Double> {
            switch self {
            case .few: return 0.3...0.6
            case .scattered: return 0.4...0.7
            case .overcast: return 0.5...0.85
            }
        }
    }

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                for cloud in clouds {
                    drawCloud(context: &context, cloud: cloud)
                }
            }
            .onAppear {
                initializeClouds(in: geometry.size)
                startAnimation(in: geometry.size)
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
        .allowsHitTesting(false)
    }

    private func drawCloud(context: inout GraphicsContext, cloud: CloudShape) {
        context.opacity = cloud.opacity

        let centerX = cloud.x
        let centerY = cloud.y
        let w = cloud.width
        let h = cloud.height

        // Build cloud from overlapping circles
        let circles: [(CGFloat, CGFloat, CGFloat)] = [
            (centerX - w * 0.25, centerY, h * 0.4),
            (centerX + w * 0.15, centerY - h * 0.1, h * 0.5),
            (centerX - w * 0.05, centerY - h * 0.15, h * 0.45),
            (centerX + w * 0.3, centerY + h * 0.05, h * 0.35),
            (centerX - w * 0.35, centerY + h * 0.05, h * 0.3),
            (centerX, centerY + h * 0.1, w * 0.45),
        ]

        for (cx, cy, radius) in circles {
            let rect = CGRect(
                x: cx - radius,
                y: cy - radius,
                width: radius * 2,
                height: radius * 2
            )
            context.fill(
                Circle().path(in: rect),
                with: .color(.white)
            )
        }
    }

    private func initializeClouds(in size: CGSize) {
        clouds = (0..<density.cloudCount).map { i in
            CloudShape(
                x: CGFloat.random(in: -100...size.width + 100),
                y: CGFloat(i) * (size.height * 0.3 / CGFloat(density.cloudCount)) + CGFloat.random(in: 20...80),
                width: CGFloat.random(in: 80...200),
                height: CGFloat.random(in: 40...80),
                opacity: Double.random(in: density.opacityRange),
                speed: CGFloat.random(in: 0.1...0.4)
            )
        }
    }

    private func startAnimation(in size: CGSize) {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { _ in
            for i in clouds.indices {
                clouds[i].x += clouds[i].speed

                if clouds[i].x > size.width + 150 {
                    clouds[i].x = -200
                    clouds[i].y = CGFloat.random(in: 20...size.height * 0.35)
                }
            }
        }
    }
}
