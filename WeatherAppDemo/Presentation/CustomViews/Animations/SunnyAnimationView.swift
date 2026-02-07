import SwiftUI

struct SunnyAnimationView: View {
    @State private var rotation: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var shimmerOffset: CGFloat = -200

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Ambient light rays
                ForEach(0..<12, id: \.self) { i in
                    let angle = Double(i) * 30

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.yellow.opacity(0.15),
                                    Color.yellow.opacity(0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3, height: geometry.size.height * 0.4)
                        .offset(y: -geometry.size.height * 0.15)
                        .rotationEffect(.degrees(angle + rotation))
                }

                // Sun glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.yellow.opacity(0.3),
                                Color.orange.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 30,
                            endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)
                    .scaleEffect(pulseScale)

                // Sun core
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                Color.yellow.opacity(0.6),
                                Color.orange.opacity(0.3)
                            ],
                            center: .center,
                            startRadius: 5,
                            endRadius: 45
                        )
                    )
                    .frame(width: 90, height: 90)
                    .blur(radius: 2)

                // Shimmer particles
                ForEach(0..<8, id: \.self) { i in
                    let angle = Double(i) * 45
                    let distance: CGFloat = 60 + CGFloat(i % 3) * 20

                    Circle()
                        .fill(Color.white.opacity(0.6))
                        .frame(width: 3, height: 3)
                        .offset(
                            x: cos(angle * .pi / 180) * distance,
                            y: sin(angle * .pi / 180) * distance
                        )
                        .scaleEffect(pulseScale)
                        .opacity(Double(1 + sin(rotation * .pi / 180 + Double(i))) * 0.3)
                }
            }
            .position(x: geometry.size.width * 0.7, y: geometry.size.height * 0.12)
            .onAppear {
                withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                    pulseScale = 1.15
                }
            }
        }
        .allowsHitTesting(false)
    }
}
