import SwiftUI

// MARK: - Design System
// Centralized design tokens for consistent UI with Dark Mode Support

enum Design {
    // MARK: - Colors (Slate Blue Theme with Dark Mode Support)
    enum Colors {
        // Primary brand colors
        static let primary = Color(hex: "3B82F6")      // Slate Blue
        static let primaryLight = Color(hex: "60A5FA") // Lighter blue
        static let primaryDark = Color(hex: "2563EB")  // Darker blue

        // Accent colors
        static let accent = Color(hex: "1E40AF")       // Deep blue
        static let accentLight = Color(hex: "3B82F6")  // Lighter accent

        // Adaptive background colors
        static var background: Color {
            Color.adaptive(light: Color(hex: "F8FAFC"), dark: Color(hex: "0F172A"))
        }
        static var card: Color {
            Color.adaptive(light: .white, dark: Color(hex: "1E293B"))
        }

        // Legacy names for compatibility
        static var backgroundLight: Color { background }
        static var cardLight: Color { card }
        static let backgroundDark = Color(hex: "0F172A")
        static let cardDark = Color(hex: "1E293B")

        // Adaptive text colors
        static var textPrimary: Color {
            Color.adaptive(light: Color(hex: "0F172A"), dark: Color(hex: "F1F5F9"))
        }
        static var textSecondary: Color {
            Color.adaptive(light: Color(hex: "64748B"), dark: Color(hex: "94A3B8"))
        }
        static var textTertiary: Color {
            Color.adaptive(light: Color(hex: "94A3B8"), dark: Color(hex: "64748B"))
        }
        static let textLight = Color.white

        // Semantic colors
        static let success = Color(hex: "10B981")         // Green
        static let warning = Color(hex: "F59E0B")         // Amber
        static let error = Color(hex: "EF4444")           // Red

        // Pro badge gradient
        static let proBadge = LinearGradient(
            colors: [Color(hex: "3B82F6"), Color(hex: "8B5CF6")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        // Paint-specific colors (adaptive for dark mode visibility)
        static var wallPaint: Color {
            Color.adaptive(light: Color(hex: "3B82F6"), dark: Color(hex: "60A5FA"))
        }
        static var ceilingPaint: Color {
            Color.adaptive(light: Color(hex: "8B5CF6"), dark: Color(hex: "A78BFA"))
        }
        static var trimPaint: Color {
            Color.adaptive(light: Color(hex: "059669"), dark: Color(hex: "34D399"))
        }
        static var primer: Color {
            Color.adaptive(light: Color(hex: "64748B"), dark: Color(hex: "94A3B8"))
        }
    }

    // MARK: - Typography
    enum Typography {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption = Font.system(size: 12, weight: .medium, design: .rounded)

        // Special sizes
        static let inputNumber = Font.system(size: 48, weight: .bold, design: .rounded)
        static let resultNumber = Font.system(size: 32, weight: .bold, design: .rounded)
        static let costValue = Font.system(size: 36, weight: .bold, design: .rounded)
    }

    // MARK: - Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let full: CGFloat = 9999
    }

    // MARK: - Shadows
    enum Shadows {
        static let sm = (color: Color.black.opacity(0.05), radius: CGFloat(4), x: CGFloat(0), y: CGFloat(2))
        static let md = (color: Color.black.opacity(0.08), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
        static let lg = (color: Color.black.opacity(0.12), radius: CGFloat(16), x: CGFloat(0), y: CGFloat(8))

        // Adaptive shadow color (more subtle in dark mode)
        static var cardShadow: Color {
            Color.adaptive(light: Color.black.opacity(0.08), dark: Color.black.opacity(0.3))
        }
    }

    // MARK: - Animation
    enum Animation {
        static let quick = SwiftUI.Animation.easeOut(duration: 0.15)
        static let normal = SwiftUI.Animation.easeInOut(duration: 0.25)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.35)
        static let bouncy = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    /// Creates an adaptive color that automatically switches between light and dark variants
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .background(Design.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.lg))
            .shadow(
                color: Design.Shadows.cardShadow,
                radius: Design.Shadows.md.radius,
                x: Design.Shadows.md.x,
                y: Design.Shadows.md.y
            )
    }

    func inputCardStyle() -> some View {
        self
            .padding(Design.Spacing.lg)
            .cardStyle()
    }
}
