
import SwiftUI

struct StartupSplash: View {
    @State private var wheelSpin: Bool = false
    @State private var lightFlash: Bool = false

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 18) {
                AptumMark()
                    .frame(width: 82, height: 82)
                    .shadow(color: .cyan.opacity(0.35), radius: 20)

                ZStack {
                    BundledImage(name: "AptumBike")
                        .frame(width: 340, height: 210)
                        .shadow(color: .cyan.opacity(0.28), radius: 20)

                    Circle()
                        .trim(from: 0.05, to: 0.36)
                        .stroke(.cyan, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 76, height: 76)
                        .rotationEffect(.degrees(wheelSpin ? 720 : 0))
                        .offset(x: -113, y: 57)

                    Circle()
                        .trim(from: 0.05, to: 0.36)
                        .stroke(.cyan, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 68, height: 68)
                        .rotationEffect(.degrees(wheelSpin ? 720 : 0))
                        .offset(x: 104, y: 58)

                    Capsule()
                        .fill(.cyan.opacity(lightFlash ? 0.75 : 0.0))
                        .frame(width: 72, height: 8)
                        .blur(radius: 7)
                        .offset(x: -136, y: -2)
                }

                Text("APTUM DASHBOARD")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .tracking(4)
                Text("Connecting to FFE0")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.cyan)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                wheelSpin = true
            }
            withAnimation(.easeInOut(duration: 0.18).repeatCount(4, autoreverses: true).delay(0.4)) {
                lightFlash = true
            }
        }
    }
}
