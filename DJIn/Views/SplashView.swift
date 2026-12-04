import SwiftUI

struct WaveShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat
    var baselineRatio: CGFloat

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let baseY = rect.height * baselineRatio
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: baseY))

        var x: CGFloat = 0
        while x <= rect.width {
            let relativeX = x / rect.width
            let y = baseY + sin(relativeX * .pi * 2 * frequency + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
            x += 4
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

struct SplashView: View {
    let onFinished: () -> Unit

    @State private var phase: CGFloat = 0
    @State private var logoScale: CGFloat = 0.72
    @State private var contentOpacity: Double = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.043, green: 0.118, blue: 0.278),
                    Color(red: 0.075, green: 0.220, blue: 0.510),
                    Color(red: 0.114, green: 0.306, blue: 0.847)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Animated Layered Waves at Bottom
            VStack {
                Spacer()
                ZStack {
                    WaveShape(phase: phase * 0.7, amplitude: 18, frequency: 1.0, baselineRatio: 0.35)
                        .fill(Color.white.opacity(0.10))
                    WaveShape(phase: -phase, amplitude: 14, frequency: 1.2, baselineRatio: 0.48)
                        .fill(Color.white.opacity(0.16))
                    WaveShape(phase: phase * 1.15, amplitude: 11, frequency: 0.9, baselineRatio: 0.62)
                        .fill(Color(red: 0.973, green: 0.980, blue: 0.988))
                }
                .frame(height: 210)
            }
            .ignoresSafeArea(edges: .bottom)

            // Center Brand
            VStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color(red: 0.145, green: 0.388, blue: 0.922))
                        .frame(width: 84, height: 84)
                        .shadow(color: Color.black.opacity(0.25), radius: 14, y: 6)

                    Text("DJ")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }

                Text("DJ'in")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Digital Campus Hub")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(red: 0.749, green: 0.859, blue: 0.996))

                ProgressView()
                    .tint(.white)
                    .padding(.top, 20)
            }
            .offset(y: -36)
            .scaleEffect(logoScale)
            .opacity(contentOpacity)

            // Footer
            VStack {
                Spacer()
                VStack(spacing: 2) {
                    Text("Created by SteVenJr Studio")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 0.278, green: 0.333, blue: 0.412))
                    Text("v1.0.0")
                        .font(.system(size: 11))
                        .foregroundColor(Color(red: 0.580, green: 0.639, blue: 0.722))
                }
                .padding(.bottom, 24)
                .opacity(contentOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                logoScale = 1.0
                contentOpacity = 1.0
            }
            withAnimation(.linear(duration: 3.4).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
                onFinished()
            }
        }
    }
}
