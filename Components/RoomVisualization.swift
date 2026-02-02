import SwiftUI

// MARK: - Room Visualization Component
// Canvas-based 2D top-down view of the room (Pro feature)

struct RoomVisualization: View {
    let length: Double  // feet
    let width: Double   // feet
    let doors: Int
    let windows: Int

    var body: some View {
        VStack(spacing: Design.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "square.on.square")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Design.Colors.primary)

                Text("Room Layout")
                    .font(Design.Typography.title2)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()
            }

            // Canvas
            Canvas { context, size in
                drawRoom(context: context, size: size)
            }
            .frame(height: 200)
            .background(
                RoundedRectangle(cornerRadius: Design.Radius.md)
                    .fill(Design.Colors.background)
            )

            // Legend
            HStack(spacing: Design.Spacing.lg) {
                LegendItem(color: Design.Colors.primary, label: "Walls")
                LegendItem(color: Color(hex: "92400E"), label: "Doors (\(doors))")
                LegendItem(color: Color(hex: "0EA5E9"), label: "Windows (\(windows))")
            }
            .font(Design.Typography.caption)
        }
        .padding(Design.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Design.Radius.xl)
                .fill(Design.Colors.card)
                .shadow(
                    color: Design.Shadows.cardShadow,
                    radius: Design.Shadows.md.radius,
                    x: Design.Shadows.md.x,
                    y: Design.Shadows.md.y
                )
        )
    }

    private func drawRoom(context: GraphicsContext, size: CGSize) {
        let padding: CGFloat = 40
        let availableWidth = size.width - (padding * 2)
        let availableHeight = size.height - (padding * 2)

        // Calculate scale to fit room in canvas
        let scaleX = availableWidth / CGFloat(length)
        let scaleY = availableHeight / CGFloat(width)
        let scale = min(scaleX, scaleY)

        // Calculate room dimensions in canvas coordinates
        let roomWidth = CGFloat(length) * scale
        let roomHeight = CGFloat(width) * scale

        // Center the room
        let offsetX = (size.width - roomWidth) / 2
        let offsetY = (size.height - roomHeight) / 2

        // Room rectangle
        let roomRect = CGRect(x: offsetX, y: offsetY, width: roomWidth, height: roomHeight)

        // Draw room outline (walls)
        let wallPath = Path(roundedRect: roomRect, cornerRadius: 4)
        context.stroke(wallPath, with: .color(Design.Colors.primary), lineWidth: 8)
        context.fill(wallPath, with: .color(Color.white.opacity(0.5)))

        // Draw doors (on bottom wall)
        let doorWidth: CGFloat = 30
        let doorHeight: CGFloat = 8
        let doorColor = Color(hex: "92400E")

        for i in 0..<doors {
            let doorSpacing = roomWidth / CGFloat(doors + 1)
            let doorX = offsetX + doorSpacing * CGFloat(i + 1) - doorWidth / 2
            let doorY = offsetY + roomHeight - 4

            let doorRect = CGRect(x: doorX, y: doorY, width: doorWidth, height: doorHeight)
            let doorPath = Path(roundedRect: doorRect, cornerRadius: 2)
            context.fill(doorPath, with: .color(doorColor))
        }

        // Draw windows (on side walls)
        let windowWidth: CGFloat = 8
        let windowHeight: CGFloat = 25
        let windowColor = Color(hex: "0EA5E9")

        let leftWindows = windows / 2
        let rightWindows = windows - leftWindows

        // Left wall windows
        for i in 0..<leftWindows {
            let windowSpacing = roomHeight / CGFloat(leftWindows + 1)
            let windowX = offsetX - 4
            let windowY = offsetY + windowSpacing * CGFloat(i + 1) - windowHeight / 2

            let windowRect = CGRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight)
            let windowPath = Path(roundedRect: windowRect, cornerRadius: 2)
            context.fill(windowPath, with: .color(windowColor))
        }

        // Right wall windows
        for i in 0..<rightWindows {
            let windowSpacing = roomHeight / CGFloat(rightWindows + 1)
            let windowX = offsetX + roomWidth - 4
            let windowY = offsetY + windowSpacing * CGFloat(i + 1) - windowHeight / 2

            let windowRect = CGRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight)
            let windowPath = Path(roundedRect: windowRect, cornerRadius: 2)
            context.fill(windowPath, with: .color(windowColor))
        }

        // Draw dimension labels
        let dimensionFont = Font.system(size: 12, weight: .medium, design: .rounded)

        // Length label (bottom)
        let lengthText = Text("\(Int(length)) ft")
            .font(dimensionFont)
            .foregroundColor(Design.Colors.textSecondary)

        context.draw(
            lengthText,
            at: CGPoint(x: size.width / 2, y: offsetY + roomHeight + 20)
        )

        // Width label (right side, rotated would be ideal but simplified here)
        let widthText = Text("\(Int(width)) ft")
            .font(dimensionFont)
            .foregroundColor(Design.Colors.textSecondary)

        context.draw(
            widthText,
            at: CGPoint(x: offsetX + roomWidth + 25, y: size.height / 2)
        )
    }
}

// MARK: - Legend Item
struct LegendItem: View {
    let color: Color
    let label: String

    var body: some View {
        HStack(spacing: Design.Spacing.xs) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 12, height: 12)

            Text(label)
                .foregroundStyle(Design.Colors.textSecondary)
        }
    }
}

// MARK: - Preview
#Preview {
    VStack {
        RoomVisualization(
            length: 12,
            width: 10,
            doors: 1,
            windows: 2
        )

        RoomVisualization(
            length: 20,
            width: 15,
            doors: 2,
            windows: 4
        )
    }
    .padding()
    .background(Design.Colors.background)
}
