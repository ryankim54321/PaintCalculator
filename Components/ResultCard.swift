import SwiftUI

// MARK: - Result Card Component
// Shows calculated paint amounts with animated numbers

struct ResultCard: View {
    let calculation: PaintCalculation
    let isPro: Bool
    let showCeiling: Bool
    let showTrim: Bool
    let showPrimer: Bool
    let onUnlockPro: () -> Void

    @State private var isAnimated = false

    var body: some View {
        VStack(spacing: Design.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "paintbrush.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Design.Colors.success)

                Text("You'll Need")
                    .font(Design.Typography.title2)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()

                // Share button (Pro only)
                if isPro {
                    ShareLink(item: shareText) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Design.Colors.primary)
                    }
                }
            }

            // Paint List
            VStack(spacing: Design.Spacing.sm) {
                // Wall Paint (always shown)
                PaintRow(
                    icon: "square.fill",
                    iconColor: Design.Colors.wallPaint,
                    label: "Wall Paint",
                    gallons: calculation.wallGallons,
                    gallonsRounded: calculation.wallGallonsRounded,
                    area: calculation.wallArea,
                    isAnimated: isAnimated
                )

                // Ceiling Paint (Pro)
                if showCeiling && calculation.ceilingGallons > 0 {
                    PaintRow(
                        icon: "rectangle.fill",
                        iconColor: Design.Colors.ceilingPaint,
                        label: "Ceiling Paint",
                        gallons: calculation.ceilingGallons,
                        gallonsRounded: calculation.ceilingGallonsRounded,
                        area: calculation.ceilingArea,
                        isAnimated: isAnimated
                    )
                }

                // Trim Paint (Pro)
                if showTrim && calculation.trimGallons > 0 {
                    PaintRow(
                        icon: "rectangle.portrait.fill",
                        iconColor: Design.Colors.trimPaint,
                        label: "Trim Paint",
                        gallons: calculation.trimGallons,
                        gallonsRounded: calculation.trimGallonsRounded,
                        area: calculation.trimArea,
                        isAnimated: isAnimated
                    )
                }

                // Primer (Pro)
                if showPrimer && calculation.primerGallons > 0 {
                    PaintRow(
                        icon: "drop.fill",
                        iconColor: Design.Colors.primer,
                        label: "Primer",
                        gallons: calculation.primerGallons,
                        gallonsRounded: calculation.primerGallonsRounded,
                        area: calculation.primerArea,
                        isAnimated: isAnimated
                    )
                }
            }

            Divider()
                .padding(.vertical, Design.Spacing.xs)

            // Cost Estimation (Pro Feature)
            if isPro, let _ = calculation.totalCost {
                CostBreakdown(calculation: calculation)
            } else {
                ProUpgradeButton(action: onUnlockPro)
            }
        }
        .padding(Design.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Design.Radius.xl)
                .fill(Design.Colors.card)
                .shadow(
                    color: Design.Shadows.cardShadow,
                    radius: Design.Shadows.lg.radius,
                    x: Design.Shadows.lg.x,
                    y: Design.Shadows.lg.y
                )
        )
        .onAppear {
            withAnimation(Design.Animation.smooth.delay(0.2)) {
                isAnimated = true
            }
        }
        .onChange(of: calculation.wallGallons) { _, _ in
            triggerAnimation()
        }
    }

    private func triggerAnimation() {
        isAnimated = false
        withAnimation(Design.Animation.smooth.delay(0.1)) {
            isAnimated = true
        }
    }

    // MARK: - Share Text
    private var shareText: String {
        var text = "Paint Calculator - Shopping List\n"
        text += "================================\n\n"

        text += "Wall Paint: \(calculation.wallGallonsRounded) gallon(s)\n"
        text += "  Coverage: \(Int(calculation.wallArea)) sq ft\n"

        if showCeiling && calculation.ceilingGallons > 0 {
            text += "\nCeiling Paint: \(calculation.ceilingGallonsRounded) gallon(s)\n"
            text += "  Coverage: \(Int(calculation.ceilingArea)) sq ft\n"
        }

        if showTrim && calculation.trimGallons > 0 {
            text += "\nTrim Paint: \(calculation.trimGallonsRounded) gallon(s)\n"
            text += "  Coverage: \(Int(calculation.trimArea)) sq ft\n"
        }

        if showPrimer && calculation.primerGallons > 0 {
            text += "\nPrimer: \(calculation.primerGallonsRounded) gallon(s)\n"
            text += "  Coverage: \(Int(calculation.primerArea)) sq ft\n"
        }

        if let total = calculation.totalCost {
            text += "\n--------------------------------\n"
            text += "Estimated Total: $\(String(format: "%.2f", total))\n"
        }

        text += "\nGenerated by Paint Calculator Pro"
        return text
    }
}

// MARK: - Paint Row
struct PaintRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let gallons: Double
    let gallonsRounded: Int
    let area: Double
    let isAnimated: Bool

    var body: some View {
        HStack(spacing: Design.Spacing.md) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(iconColor)
                .frame(width: 32)

            // Label
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Design.Typography.body)
                    .foregroundStyle(Design.Colors.textPrimary)

                Text("\(Int(area)) sq ft")
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
            }

            Spacer()

            // Gallons
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(isAnimated ? gallonsRounded : 0)")
                    .font(Design.Typography.resultNumber)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .contentTransition(.numericText(value: Double(gallonsRounded)))
                    .animation(Design.Animation.smooth, value: isAnimated)

                Text(gallonsRounded == 1 ? "gallon" : "gallons")
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
            }
        }
        .padding(.vertical, Design.Spacing.xs)
    }
}

// MARK: - Cost Breakdown (Pro)
struct CostBreakdown: View {
    let calculation: PaintCalculation

    var body: some View {
        VStack(spacing: Design.Spacing.sm) {
            HStack {
                Text("Estimated Cost")
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()

                if let total = calculation.totalCost {
                    Text("$\(total, specifier: "%.2f")")
                        .font(Design.Typography.costValue)
                        .foregroundStyle(Design.Colors.success)
                }
            }

            // Breakdown
            if let wallCost = calculation.wallCost {
                CostRow(label: "Wall Paint", amount: wallCost)
            }
            if let ceilingCost = calculation.ceilingCost {
                CostRow(label: "Ceiling Paint", amount: ceilingCost)
            }
            if let trimCost = calculation.trimCost {
                CostRow(label: "Trim Paint", amount: trimCost)
            }
            if let primerCost = calculation.primerCost {
                CostRow(label: "Primer", amount: primerCost)
            }
        }
    }
}

struct CostRow: View {
    let label: String
    let amount: Double

    var body: some View {
        HStack {
            Text(label)
                .font(Design.Typography.caption)
                .foregroundStyle(Design.Colors.textSecondary)

            Spacer()

            Text("$\(amount, specifier: "%.2f")")
                .font(Design.Typography.caption)
                .foregroundStyle(Design.Colors.textSecondary)
        }
    }
}

// MARK: - Pro Upgrade Button
struct ProUpgradeButton: View {
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            HapticManager.shared.impact(.medium)
            action()
        }) {
            HStack(spacing: Design.Spacing.sm) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .semibold))

                Text("Unlock Cost Estimates")
                    .font(Design.Typography.headline)

                Spacer()

                Text("PRO")
                    .font(Design.Typography.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, Design.Spacing.sm)
                    .padding(.vertical, Design.Spacing.xs)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                    )
            }
            .foregroundStyle(.white)
            .padding(Design.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .fill(Design.Colors.proBadge)
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.98 : 1)
        .animation(Design.Animation.quick, value: isPressed)
    }
}

// MARK: - Preview
#Preview {
    let room = PaintRoom(
        length: 12,
        width: 10,
        height: 8,
        doors: 1,
        windows: 2,
        coats: 2,
        includeCeiling: true,
        includeBaseboard: true,
        includePrimer: true
    )

    let calc = PaintCalculation.calculate(room: room)

    return VStack {
        ResultCard(
            calculation: calc,
            isPro: false,
            showCeiling: true,
            showTrim: true,
            showPrimer: true,
            onUnlockPro: {}
        )

        ResultCard(
            calculation: PaintCalculation.calculate(
                room: room,
                wallPaintCost: 35.99,
                ceilingPaintCost: 32.99,
                trimPaintCost: 29.99,
                primerCost: 24.99
            ),
            isPro: true,
            showCeiling: true,
            showTrim: true,
            showPrimer: true,
            onUnlockPro: {}
        )
    }
    .padding()
    .background(Design.Colors.background)
}
