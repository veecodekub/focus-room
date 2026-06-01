import SwiftUI

struct FocusBackdrop: View {
    let sound: AmbientSound
    let isRunning: Bool

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let base = CGRect(origin: .zero, size: size)
                context.fill(Path(base), with: .linearGradient(
                    Gradient(colors: palette),
                    startPoint: .zero,
                    endPoint: CGPoint(x: size.width, y: size.height)
                ))

                for index in 0..<5 {
                    let progress = (sin(t * 0.12 + Double(index)) + 1) / 2
                    let x = size.width * (0.15 + 0.18 * Double(index)) + progress * 34
                    let y = size.height * (0.18 + 0.12 * Double(index % 3))
                    let radius = CGFloat(180 + index * 36)
                    let rect = CGRect(x: x - radius / 2, y: y - radius / 2, width: radius, height: radius)
                    context.fill(Path(ellipseIn: rect), with: .radialGradient(
                        Gradient(colors: [glowColor.opacity(isRunning ? 0.24 : 0.14), .clear]),
                        center: CGPoint(x: rect.midX, y: rect.midY),
                        startRadius: 0,
                        endRadius: radius / 2
                    ))
                }
            }
        }
        .ignoresSafeArea()
        .overlay(.regularMaterial.opacity(0.2))
    }

    private var palette: [Color] {
        switch sound {
        case .rain:
            [Color(red: 0.09, green: 0.13, blue: 0.18), Color(red: 0.16, green: 0.25, blue: 0.28), Color(red: 0.05, green: 0.08, blue: 0.12)]
        case .cafe:
            [Color(red: 0.18, green: 0.12, blue: 0.10), Color(red: 0.28, green: 0.20, blue: 0.15), Color(red: 0.08, green: 0.08, blue: 0.10)]
        case .night:
            [Color(red: 0.06, green: 0.07, blue: 0.14), Color(red: 0.12, green: 0.14, blue: 0.24), Color(red: 0.02, green: 0.03, blue: 0.06)]
        case .silence:
            [Color(red: 0.10, green: 0.11, blue: 0.12), Color(red: 0.15, green: 0.16, blue: 0.17), Color(red: 0.05, green: 0.05, blue: 0.06)]
        }
    }

    private var glowColor: Color {
        switch sound {
        case .rain: .cyan
        case .cafe: .orange
        case .night: .indigo
        case .silence: .white
        }
    }
}
