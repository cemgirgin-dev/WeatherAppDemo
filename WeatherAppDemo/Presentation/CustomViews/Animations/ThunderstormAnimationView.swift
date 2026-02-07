import SwiftUI

struct ThunderstormAnimationView: View {
    @State private var lightningOpacity: Double = 0
    @State private var flashOpacity: Double = 0
    @State private var lightningPath: [CGPoint] = []
    @State private var showLightning = false
    @State private var animationTimer: Timer?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Screen flash effect
                Rectangle()
                    .fill(Color.white)
                    .opacity(flashOpacity)

                // Lightning bolt
                if showLightning {
                    Canvas { context, size in
                        guard lightningPath.count > 1 else { return }

                        // Main bolt
                        var mainPath = Path()
                        mainPath.move(to: lightningPath[0])
                        for i in 1..<lightningPath.count {
                            mainPath.addLine(to: lightningPath[i])
                        }

                        // Glow effect
                        context.opacity = lightningOpacity * 0.5
                        context.stroke(mainPath, with: .color(.white), lineWidth: 8)
                        context.addFilter(.blur(radius: 10))

                        // Core bolt
                        context.opacity = lightningOpacity
                        context.stroke(mainPath, with: .color(.white), lineWidth: 3)

                        // Inner bright core
                        context.opacity = lightningOpacity
                        context.stroke(mainPath, with: .color(Color(red: 0.8, green: 0.85, blue: 1.0)), lineWidth: 1.5)

                        // Branch bolts
                        for i in stride(from: 2, to: lightningPath.count - 1, by: 3) {
                            let branchLength = CGFloat.random(in: 20...60)
                            let branchAngle = CGFloat.random(in: -0.8...0.8)
                            let branchEnd = CGPoint(
                                x: lightningPath[i].x + cos(branchAngle) * branchLength,
                                y: lightningPath[i].y + sin(branchAngle + .pi / 2) * branchLength
                            )

                            var branchPath = Path()
                            branchPath.move(to: lightningPath[i])
                            branchPath.addLine(to: branchEnd)

                            context.opacity = lightningOpacity * 0.6
                            context.stroke(branchPath, with: .color(.white), lineWidth: 1.5)
                        }
                    }
                    .opacity(lightningOpacity)
                }

                // Rain overlay
                RainAnimationView(intensity: .heavy)
            }
            .onAppear {
                startLightningCycle(in: geometry.size)
            }
            .onDisappear {
                animationTimer?.invalidate()
            }
        }
        .allowsHitTesting(false)
    }

    private func generateLightningPath(in size: CGSize) -> [CGPoint] {
        var points: [CGPoint] = []
        let startX = CGFloat.random(in: size.width * 0.2...size.width * 0.8)
        var currentPoint = CGPoint(x: startX, y: -10)
        points.append(currentPoint)

        let segments = Int.random(in: 8...15)
        let endY = CGFloat.random(in: size.height * 0.4...size.height * 0.7)
        let segmentHeight = endY / CGFloat(segments)

        for _ in 0..<segments {
            let nextX = currentPoint.x + CGFloat.random(in: -40...40)
            let nextY = currentPoint.y + segmentHeight + CGFloat.random(in: -10...10)
            currentPoint = CGPoint(x: nextX, y: nextY)
            points.append(currentPoint)
        }

        return points
    }

    private func startLightningCycle(in size: CGSize) {
        triggerLightning(in: size)

        animationTimer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 3...8), repeats: true) { _ in
            triggerLightning(in: size)
        }
    }

    private func triggerLightning(in size: CGSize) {
        lightningPath = generateLightningPath(in: size)
        showLightning = true

        // Flash sequence
        withAnimation(.easeIn(duration: 0.05)) {
            flashOpacity = 0.4
            lightningOpacity = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeOut(duration: 0.1)) {
                flashOpacity = 0
                lightningOpacity = 0.3
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeIn(duration: 0.05)) {
                flashOpacity = 0.2
                lightningOpacity = 0.8
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.3)) {
                flashOpacity = 0
                lightningOpacity = 0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            showLightning = false
        }
    }
}
