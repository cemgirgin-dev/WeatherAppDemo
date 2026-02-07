import SwiftUI

struct MistAnimationView: View {
    @State private var offset1: CGFloat = -100
    @State private var offset2: CGFloat = 100
    @State private var offset3: CGFloat = -50
    @State private var opacity1: Double = 0.3
    @State private var opacity2: Double = 0.2
    @State private var opacity3: Double = 0.25

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Fog layer 1 - bottom
                fogLayer(
                    width: geometry.size.width * 1.5,
                    height: geometry.size.height * 0.4,
                    yPosition: geometry.size.height * 0.7,
                    offset: offset1,
                    opacity: opacity1
                )

                // Fog layer 2 - middle
                fogLayer(
                    width: geometry.size.width * 1.3,
                    height: geometry.size.height * 0.35,
                    yPosition: geometry.size.height * 0.5,
                    offset: offset2,
                    opacity: opacity2
                )

                // Fog layer 3 - top
                fogLayer(
                    width: geometry.size.width * 1.4,
                    height: geometry.size.height * 0.3,
                    yPosition: geometry.size.height * 0.3,
                    offset: offset3,
                    opacity: opacity3
                )

                // Floating particles
                ForEach(0..<15, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: CGFloat.random(in: 4...12), height: CGFloat.random(in: 4...12))
                        .blur(radius: 3)
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: geometry.size.height * 0.2...geometry.size.height * 0.8)
                        )
                        .offset(x: offset1 * CGFloat(i % 3 == 0 ? 0.3 : -0.2))
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                    offset1 = 100
                    opacity1 = 0.5
                }
                withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                    offset2 = -100
                    opacity2 = 0.4
                }
                withAnimation(.easeInOut(duration: 12).repeatForever(autoreverses: true)) {
                    offset3 = 80
                    opacity3 = 0.45
                }
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func fogLayer(width: CGFloat, height: CGFloat, yPosition: CGFloat, offset: CGFloat, opacity: Double) -> some View {
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        Color.white.opacity(opacity),
                        Color.white.opacity(opacity * 0.5),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: width * 0.4
                )
            )
            .frame(width: width, height: height)
            .blur(radius: 30)
            .position(x: UIScreen.main.bounds.width / 2 + offset, y: yPosition)
    }
}
