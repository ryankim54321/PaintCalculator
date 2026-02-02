import SwiftUI

// MARK: - Onboarding View
// Beautiful 3-screen onboarding to hook users

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "paintbrush.fill",
            iconColor: Design.Colors.primary,
            title: "Calculate Paint",
            subtitle: "Get accurate paint estimates for any room in seconds",
            backgroundColor: Design.Colors.background
        ),
        OnboardingPage(
            icon: "checkmark.circle.fill",
            iconColor: Design.Colors.success,
            title: "Never Run Short",
            subtitle: "Our 10% buffer ensures you always have enough paint to finish",
            backgroundColor: Design.Colors.background
        ),
        OnboardingPage(
            icon: "dollarsign.circle.fill",
            iconColor: Color(hex: "EF4444"),
            title: "Save Money",
            subtitle: "Buy exactly what you need and avoid costly returns",
            backgroundColor: Design.Colors.background
        )
    ]

    var body: some View {
        ZStack {
            // Background
            pages[currentPage].backgroundColor
                .ignoresSafeArea()
                .animation(Design.Animation.smooth, value: currentPage)

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(Design.Typography.callout)
                    .foregroundStyle(Design.Colors.textSecondary)
                    .padding()
                }

                Spacer()

                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                Spacer()

                // Page Indicators
                HStack(spacing: Design.Spacing.sm) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Design.Colors.primary : Design.Colors.textSecondary.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(Design.Animation.smooth, value: currentPage)
                    }
                }
                .padding(.bottom, Design.Spacing.lg)

                // Continue/Get Started Button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation(Design.Animation.smooth) {
                            currentPage += 1
                        }
                        HapticManager.shared.impact(.light)
                    } else {
                        completeOnboarding()
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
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
                .padding(.bottom, Design.Spacing.xxl)
            }
        }
    }

    private func completeOnboarding() {
        HapticManager.shared.success()
        withAnimation(Design.Animation.smooth) {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let backgroundColor: Color
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: Design.Spacing.lg) {
            // Icon
            Image(systemName: page.icon)
                .font(.system(size: 80))
                .foregroundStyle(page.iconColor)
                .symbolEffect(.pulse, options: .repeating.speed(0.5))

            // Title
            Text(page.title)
                .font(Design.Typography.largeTitle)
                .foregroundStyle(Design.Colors.textPrimary)
                .multilineTextAlignment(.center)

            // Subtitle
            Text(page.subtitle)
                .font(Design.Typography.body)
                .foregroundStyle(Design.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Design.Spacing.xl)
        }
        .padding(Design.Spacing.lg)
    }
}

// MARK: - Preview
#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
