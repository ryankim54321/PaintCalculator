import SwiftUI

// MARK: - Input Card Component
// Beautiful, large input with stepper controls and tap-to-type

struct InputCard: View {
    let config: InputConfig
    @Binding var value: Double
    @State private var isEditing = false
    @State private var showNumberInput = false
    @State private var textValue = ""

    var body: some View {
        VStack(spacing: Design.Spacing.sm) {
            // Header
            HStack {
                Image(systemName: config.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Design.Colors.primary)

                Text(config.title)
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()
            }

            // Value Display - Tappable
            Button(action: {
                textValue = formattedValue
                showNumberInput = true
                HapticManager.shared.light()
            }) {
                HStack(alignment: .firstTextBaseline, spacing: Design.Spacing.xs) {
                    Text(formattedValue)
                        .font(Design.Typography.inputNumber)
                        .foregroundStyle(Design.Colors.textPrimary)
                        .contentTransition(.numericText(value: value))
                        .animation(Design.Animation.quick, value: value)

                    if !config.unit.isEmpty {
                        Text(config.unit)
                            .font(Design.Typography.callout)
                            .foregroundStyle(Design.Colors.textSecondary)
                    }

                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Design.Colors.primary.opacity(0.5))
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, Design.Spacing.sm)
            }
            .buttonStyle(.plain)

            // Stepper Controls
            HStack(spacing: Design.Spacing.md) {
                StepperButton(icon: "minus", isEnabled: value > config.range.lowerBound) {
                    adjustValue(by: -config.step)
                }

                // Slider
                Slider(
                    value: $value,
                    in: config.range,
                    step: config.step
                ) { editing in
                    isEditing = editing
                    if editing {
                        HapticManager.shared.impact(.light)
                    }
                }
                .tint(Design.Colors.primary)
                .onChange(of: value) { _, _ in
                    if isEditing {
                        HapticManager.shared.selection()
                    }
                }

                StepperButton(icon: "plus", isEnabled: value < config.range.upperBound) {
                    adjustValue(by: config.step)
                }
            }
        }
        .inputCardStyle()
        .sheet(isPresented: $showNumberInput) {
            NumberInputSheet(
                title: config.title,
                unit: config.unit,
                value: $value,
                range: config.range,
                step: config.step,
                textValue: $textValue
            )
            .presentationDetents([.height(280)])
            .presentationDragIndicator(.visible)
        }
    }

    private var formattedValue: String {
        if config.step >= 1 {
            return String(format: "%.0f", value)
        } else if config.step >= 0.5 {
            return String(format: "%.1f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }

    private func adjustValue(by amount: Double) {
        let newValue = value + amount
        if config.range.contains(newValue) {
            withAnimation(Design.Animation.smooth) {
                value = newValue
            }
            HapticManager.shared.impact(.medium)
        } else {
            HapticManager.shared.notification(.warning)
        }
    }
}

// MARK: - Number Input Sheet
struct NumberInputSheet: View {
    let title: String
    let unit: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    @Binding var textValue: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: Design.Spacing.lg) {
                // Input field
                VStack(spacing: Design.Spacing.sm) {
                    Text("Enter \(title)")
                        .font(Design.Typography.headline)
                        .foregroundStyle(Design.Colors.textPrimary)

                    HStack(spacing: Design.Spacing.sm) {
                        TextField("", text: $textValue)
                            .font(Design.Typography.largeTitle)
                            .foregroundStyle(Design.Colors.textPrimary)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.center)
                            .focused($isFocused)
                            .padding(Design.Spacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: Design.Radius.md)
                                    .fill(Design.Colors.background)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: Design.Radius.md)
                                    .stroke(Design.Colors.primary, lineWidth: 2)
                            )

                        if !unit.isEmpty {
                            Text(unit)
                                .font(Design.Typography.title)
                                .foregroundStyle(Design.Colors.textSecondary)
                        }
                    }

                    // Range hint
                    Text("Min: \(formatNumber(range.lowerBound))\(unit.isEmpty ? "" : " \(unit)") (max: 10,000)")
                        .font(Design.Typography.caption)
                        .foregroundStyle(Design.Colors.textSecondary)
                }
                .padding(.horizontal, Design.Spacing.lg)

                Spacer()

                // Done button
                Button(action: saveValue) {
                    Text("Done")
                        .font(Design.Typography.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(Design.Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: Design.Radius.md)
                                .fill(Design.Colors.primary)
                        )
                }
                .padding(.horizontal, Design.Spacing.lg)
                .padding(.bottom, Design.Spacing.lg)
            }
            .padding(.top, Design.Spacing.lg)
            .background(Design.Colors.card.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(Design.Colors.textSecondary)
                }
            }
        }
        .onAppear {
            isFocused = true
        }
    }

    private func formatNumber(_ num: Double) -> String {
        if step >= 1 {
            return String(format: "%.0f", num)
        } else if step >= 0.5 {
            return String(format: "%.1f", num)
        } else {
            return String(format: "%.2f", num)
        }
    }

    private func saveValue() {
        if let newValue = Double(textValue) {
            // Allow values beyond slider range, but enforce reasonable bounds
            let clampedValue = max(newValue, range.lowerBound)
            let cappedValue = min(clampedValue, 10000)
            // Round to nearest step
            let roundedValue = (cappedValue / step).rounded() * step
            withAnimation(Design.Animation.smooth) {
                value = roundedValue
            }
            HapticManager.shared.success()
        } else {
            HapticManager.shared.notification(.error)
        }
        dismiss()
    }
}

// MARK: - Stepper Button
struct StepperButton: View {
    let icon: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(isEnabled ? Design.Colors.primary : Design.Colors.textSecondary.opacity(0.5))
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(isEnabled ? Design.Colors.primary.opacity(0.1) : Color.clear)
                )
        }
        .disabled(!isEnabled)
        .buttonStyle(.plain)
    }
}

// MARK: - Integer Input Card (for doors/windows)
struct IntegerInputCard: View {
    let config: InputConfig
    @Binding var value: Int

    private var doubleBinding: Binding<Double> {
        Binding(
            get: { Double(value) },
            set: { value = Int($0) }
        )
    }

    var body: some View {
        InputCard(config: config, value: doubleBinding)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: Design.Spacing.md) {
        InputCard(
            config: .roomLength,
            value: .constant(12)
        )

        InputCard(
            config: .roomHeight,
            value: .constant(8)
        )

        IntegerInputCard(
            config: .doors,
            value: .constant(2)
        )
    }
    .padding()
    .background(Design.Colors.background)
}
