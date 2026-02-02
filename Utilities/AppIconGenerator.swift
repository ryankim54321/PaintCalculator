import SwiftUI

// MARK: - App Icon Generator

// Option 1: Paint Bucket Pouring
struct AppIconView: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let s = canvasSize.width

            // Background gradient
            let bgRect = CGRect(origin: .zero, size: canvasSize)
            let gradient = Gradient(colors: [
                Color(hex: "3B82F6"),
                Color(hex: "1E40AF")
            ])
            context.fill(
                Path(bgRect),
                with: .linearGradient(
                    gradient,
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: s, y: s)
                )
            )

            // Paint bucket body
            let bucketWidth = s * 0.5
            let bucketHeight = s * 0.45
            let bucketX = (s - bucketWidth) / 2
            let bucketY = s * 0.35

            // Bucket shape (trapezoid)
            var bucketPath = Path()
            bucketPath.move(to: CGPoint(x: bucketX + bucketWidth * 0.1, y: bucketY))
            bucketPath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.9, y: bucketY))
            bucketPath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.85, y: bucketY + bucketHeight))
            bucketPath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.15, y: bucketY + bucketHeight))
            bucketPath.closeSubpath()
            context.fill(bucketPath, with: .color(.white))

            // Bucket rim
            let rimRect = CGRect(x: bucketX, y: bucketY - s * 0.04, width: bucketWidth, height: s * 0.08)
            context.fill(Path(roundedRect: rimRect, cornerRadius: s * 0.02), with: .color(.white))

            // Handle
            var handlePath = Path()
            handlePath.addArc(
                center: CGPoint(x: s / 2, y: bucketY - s * 0.02),
                radius: s * 0.18,
                startAngle: .degrees(180),
                endAngle: .degrees(0),
                clockwise: false
            )
            context.stroke(handlePath, with: .color(.white), lineWidth: s * 0.035)

            // Paint pouring
            var pourPath = Path()
            pourPath.move(to: CGPoint(x: bucketX + bucketWidth * 0.85, y: bucketY + s * 0.02))
            pourPath.addQuadCurve(
                to: CGPoint(x: s * 0.78, y: s * 0.85),
                control: CGPoint(x: s * 0.9, y: s * 0.5)
            )
            pourPath.addLine(to: CGPoint(x: s * 0.68, y: s * 0.85))
            pourPath.addQuadCurve(
                to: CGPoint(x: bucketX + bucketWidth * 0.75, y: bucketY + s * 0.02),
                control: CGPoint(x: s * 0.8, y: s * 0.45)
            )
            pourPath.closeSubpath()
            context.fill(pourPath, with: .color(.white.opacity(0.9)))

            // Paint puddle
            let puddleRect = CGRect(x: s * 0.55, y: s * 0.82, width: s * 0.35, height: s * 0.1)
            context.fill(Path(ellipseIn: puddleRect), with: .color(.white.opacity(0.8)))

            // Blue stripe on bucket
            var stripePath = Path()
            stripePath.move(to: CGPoint(x: bucketX + bucketWidth * 0.15, y: bucketY + bucketHeight * 0.3))
            stripePath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.85, y: bucketY + bucketHeight * 0.3))
            stripePath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.83, y: bucketY + bucketHeight * 0.5))
            stripePath.addLine(to: CGPoint(x: bucketX + bucketWidth * 0.17, y: bucketY + bucketHeight * 0.5))
            stripePath.closeSubpath()
            context.fill(stripePath, with: .color(Color(hex: "3B82F6")))
        }
        .frame(width: size, height: size)
    }
}

// Option 2: Simple Paint Bucket
struct AppIconViewSimple: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "3B82F6"), Color(hex: "1E40AF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                // Handle
                Capsule()
                    .stroke(.white, lineWidth: size * 0.025)
                    .frame(width: size * 0.3, height: size * 0.15)
                    .offset(y: size * 0.04)

                // Bucket
                ZStack(alignment: .top) {
                    UnevenRoundedRectangle(
                        topLeadingRadius: size * 0.02,
                        bottomLeadingRadius: size * 0.06,
                        bottomTrailingRadius: size * 0.06,
                        topTrailingRadius: size * 0.02
                    )
                    .fill(.white)
                    .frame(width: size * 0.45, height: size * 0.4)

                    RoundedRectangle(cornerRadius: size * 0.015)
                        .fill(Color(hex: "2563EB"))
                        .frame(width: size * 0.35, height: size * 0.12)
                        .offset(y: size * 0.14)
                }
            }
            .shadow(color: .black.opacity(0.2), radius: size * 0.02, x: 0, y: size * 0.01)

            // Paint drips
            Circle()
                .fill(.white.opacity(0.85))
                .frame(width: size * 0.12, height: size * 0.12)
                .offset(x: size * 0.22, y: size * 0.32)

            Circle()
                .fill(.white.opacity(0.7))
                .frame(width: size * 0.06, height: size * 0.06)
                .offset(x: size * 0.28, y: size * 0.38)
        }
        .frame(width: size, height: size)
    }
}

// Option 3: Clean Modern
struct AppIconViewClean: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Color(hex: "3B82F6")

            ZStack {
                VStack(spacing: 0) {
                    Capsule()
                        .fill(.white)
                        .frame(width: size * 0.52, height: size * 0.07)

                    TrapezoidShape()
                        .fill(.white)
                        .frame(width: size * 0.48, height: size * 0.38)
                        .offset(y: -size * 0.01)
                }
                .offset(y: size * 0.08)

                Circle()
                    .stroke(.white, lineWidth: size * 0.03)
                    .frame(width: size * 0.28, height: size * 0.28)
                    .mask(
                        Rectangle()
                            .frame(height: size * 0.15)
                            .offset(y: -size * 0.07)
                    )
                    .offset(y: -size * 0.1)

                VStack(spacing: 0) {
                    Spacer()
                    HStack(alignment: .bottom, spacing: size * 0.02) {
                        Capsule()
                            .fill(.white.opacity(0.9))
                            .frame(width: size * 0.045, height: size * 0.12)
                        Capsule()
                            .fill(.white.opacity(0.9))
                            .frame(width: size * 0.045, height: size * 0.18)
                        Capsule()
                            .fill(.white.opacity(0.9))
                            .frame(width: size * 0.045, height: size * 0.08)
                    }
                    .offset(x: size * 0.18)
                }
                .frame(height: size * 0.5)
                .offset(y: size * 0.2)
            }
            .shadow(color: .black.opacity(0.15), radius: size * 0.02, x: 0, y: size * 0.015)
        }
        .frame(width: size, height: size)
    }
}

struct TrapezoidShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset: CGFloat = rect.width * 0.08
        path.move(to: CGPoint(x: inset, y: 0))
        path.addLine(to: CGPoint(x: rect.width - inset, y: 0))
        path.addLine(to: CGPoint(x: rect.width - inset * 2, y: rect.height))
        path.addLine(to: CGPoint(x: inset * 2, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// Full screen single icon view
struct AppIconExportView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Text("App Icon Options")
                    .font(.largeTitle.bold())
                    .foregroundColor(.primary)
                    .padding(.top, 50)

                // Option 1
                VStack(spacing: 10) {
                    AppIconView(size: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 44))
                        .shadow(radius: 8)
                    Text("1: Pouring")
                        .font(.headline)
                        .foregroundColor(.primary)
                }

                // Option 2
                VStack(spacing: 10) {
                    AppIconViewSimple(size: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 44))
                        .shadow(radius: 8)
                    Text("2: Simple")
                        .font(.headline)
                        .foregroundColor(.primary)
                }

                // Option 3
                VStack(spacing: 10) {
                    AppIconViewClean(size: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 44))
                        .shadow(radius: 8)
                    Text("3: Clean")
                        .font(.headline)
                        .foregroundColor(.primary)
                }

                Spacer(minLength: 50)
            }
            .frame(maxWidth: .infinity)
        }
        .background(Color.gray.opacity(0.15))
    }
}

#Preview {
    AppIconExportView()
}
