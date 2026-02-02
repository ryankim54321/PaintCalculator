import SwiftUI
import StoreKit

// MARK: - Paywall View
struct PaywallView: View {
    @Binding var isPro: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    @State private var selectedProduct: Product?
    @State private var products: [Product] = []
    @State private var selectedPlanIndex = 1 // Default to lifetime (best value)

    // Product IDs
    private let monthlyId = AppConfig.ProductIDs.monthlyPro
    private let lifetimeId = AppConfig.ProductIDs.lifetimePro

    // Subscription Group ID from App Store Connect
    private let subscriptionGroupId = "20B39F33-D1E2-4F56-89AB-CD1234567890"

    private var monthlyProduct: Product? {
        products.first { $0.id == monthlyId }
    }

    private var lifetimeProduct: Product? {
        products.first { $0.id == lifetimeId }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Design.Spacing.xl) {
                    // Header
                    headerSection

                    // Features
                    featuresSection

                    // Subscription Store View for monthly subscription
                    subscriptionSection

                    // Divider with "OR" text
                    orDivider

                    // Lifetime Option
                    lifetimeSection

                    // Restore
                    restoreButton
                }
                .padding(Design.Spacing.lg)
            }
            .background(Design.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Design.Colors.textSecondary)
                    }
                }
            }
        }
        .task {
            await loadProducts()
        }
        .onInAppPurchaseCompletion { product, result in
            await handlePurchaseCompletion(product: product, result: result)
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Pro Badge
            HStack(spacing: Design.Spacing.xs) {
                Image(systemName: "star.fill")
                Text("PRO")
                Image(systemName: "star.fill")
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, Design.Spacing.lg)
            .padding(.vertical, Design.Spacing.sm)
            .background(
                Capsule()
                    .fill(Design.Colors.proBadge)
            )

            Text("Unlock Full Power")
                .font(Design.Typography.largeTitle)
                .foregroundStyle(Design.Colors.textPrimary)

            Text("Ceiling, trim, primer calculations, cost estimates, and room visualization")
                .font(Design.Typography.body)
                .foregroundStyle(Design.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, Design.Spacing.lg)
    }

    // MARK: - Features
    private var featuresSection: some View {
        VStack(spacing: Design.Spacing.md) {
            FeatureRow(
                icon: "rectangle.stack.fill",
                title: "Ceiling & Trim",
                description: "Calculate ceiling, baseboard, and trim paint separately"
            )

            FeatureRow(
                icon: "drop.fill",
                title: "Primer Calculator",
                description: "Get accurate primer estimates for new or bare surfaces"
            )

            FeatureRow(
                icon: "dollarsign.circle.fill",
                title: "Cost Estimation",
                description: "Enter paint prices for accurate budget planning"
            )

            FeatureRow(
                icon: "square.on.square",
                title: "Room Visualization",
                description: "See your room layout with door and window placement"
            )
        }
        .padding(Design.Spacing.lg)
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.xl))
        .shadow(
            color: Design.Shadows.cardShadow,
            radius: Design.Shadows.md.radius,
            x: Design.Shadows.md.x,
            y: Design.Shadows.md.y
        )
    }

    // MARK: - Subscription Section (using SubscriptionStoreView)
    private var subscriptionSection: some View {
        VStack(spacing: Design.Spacing.sm) {
            Text("Subscribe Monthly")
                .font(Design.Typography.headline)
                .foregroundStyle(Design.Colors.textPrimary)

            SubscriptionStoreView(groupID: subscriptionGroupId) {
                VStack(spacing: Design.Spacing.sm) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Design.Colors.proBadge)
                    Text("Monthly Pro")
                        .font(Design.Typography.title)
                        .foregroundStyle(Design.Colors.textPrimary)
                }
                .padding()
            }
            .subscriptionStoreButtonLabel(.multiline)
            .subscriptionStorePickerItemBackground(.thinMaterial)
            .storeButton(.visible, for: .policies)
            .storeButton(.visible, for: .restorePurchases)
        }
        .padding(Design.Spacing.lg)
        .background(Design.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: Design.Radius.xl))
    }

    // MARK: - Or Divider
    private var orDivider: some View {
        HStack {
            Rectangle()
                .fill(Design.Colors.textSecondary.opacity(0.3))
                .frame(height: 1)
            Text("OR")
                .font(Design.Typography.caption)
                .foregroundStyle(Design.Colors.textSecondary)
                .padding(.horizontal, Design.Spacing.sm)
            Rectangle()
                .fill(Design.Colors.textSecondary.opacity(0.3))
                .frame(height: 1)
        }
    }

    // MARK: - Lifetime Section
    private var lifetimeSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Lifetime Option Card
            VStack(spacing: Design.Spacing.sm) {
                Text("BEST VALUE")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(Design.Colors.success)
                    )

                Text("Lifetime Access")
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Text(lifetimeProduct?.displayPrice ?? "$4.99")
                    .font(Design.Typography.largeTitle)
                    .foregroundStyle(Design.Colors.textPrimary)

                Text("One-time purchase • Never pay again")
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
            }
            .padding(Design.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(Design.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: Design.Radius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: Design.Radius.xl)
                    .stroke(Design.Colors.success, lineWidth: 2)
            )

            // Purchase Button for Lifetime
            Button(action: purchaseLifetime) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Get Lifetime Access")
                            .font(Design.Typography.headline)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(Design.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: Design.Radius.md)
                        .fill(Design.Colors.proBadge)
                )
                .foregroundStyle(.white)
            }
            .disabled(isLoading)
            .buttonStyle(.plain)

            // Terms and Privacy for lifetime purchase
            VStack(spacing: Design.Spacing.xs) {
                HStack(spacing: Design.Spacing.md) {
                    Link("Terms of Use", destination: AppConfig.termsOfUseURL)
                    Text("•")
                    Link("Privacy Policy", destination: AppConfig.privacyPolicyURL)
                }
                .font(Design.Typography.caption)
                .foregroundStyle(Design.Colors.primary)
            }
        }
    }

    // MARK: - Restore Button
    private var restoreButton: some View {
        Button(action: restore) {
            Text("Restore Purchase")
                .font(Design.Typography.callout)
                .foregroundStyle(Design.Colors.primary)
        }
    }

    // MARK: - StoreKit Methods
    private func loadProducts() async {
        do {
            products = try await Product.products(for: [monthlyId, lifetimeId])
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    private func handlePurchaseCompletion(product: Product, result: Result<Product.PurchaseResult, any Error>) async {
        switch result {
        case .success(let purchaseResult):
            switch purchaseResult {
            case .success(let verification):
                if case .verified(_) = verification {
                    await MainActor.run {
                        isPro = true
                        HapticManager.shared.success()
                        dismiss()
                    }
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        case .failure(let error):
            print("Purchase failed: \(error)")
        }
    }

    private func purchaseLifetime() {
        guard let product = lifetimeProduct else {
            print("Product not available")
            return
        }

        isLoading = true

        Task {
            do {
                let result = try await product.purchase()

                switch result {
                case .success(let verification):
                    switch verification {
                    case .verified(_):
                        await MainActor.run {
                            isPro = true
                            isLoading = false
                            HapticManager.shared.success()
                            dismiss()
                        }
                    case .unverified(_, _):
                        await MainActor.run {
                            isLoading = false
                        }
                    }
                case .userCancelled:
                    await MainActor.run {
                        isLoading = false
                    }
                case .pending:
                    await MainActor.run {
                        isLoading = false
                    }
                @unknown default:
                    await MainActor.run {
                        isLoading = false
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                }
                print("Purchase failed: \(error)")
            }
        }
    }

    private func restore() {
        Task {
            do {
                try await AppStore.sync()

                for await result in Transaction.currentEntitlements {
                    if case .verified(let transaction) = result {
                        if transaction.productID == monthlyId || transaction.productID == lifetimeId {
                            await MainActor.run {
                                isPro = true
                                HapticManager.shared.success()
                                dismiss()
                            }
                            return
                        }
                    }
                }
            } catch {
                print("Restore failed: \(error)")
            }
        }
    }
}

// MARK: - Pricing Option
struct PricingOption: View {
    let title: String
    let price: String
    let subtitle: String
    let isSelected: Bool
    let badge: String?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(Design.Colors.success)
                        )
                }

                Text(title)
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Text(subtitle)
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
            }

            Spacer()

            Text(price)
                .font(Design.Typography.title)
                .foregroundStyle(Design.Colors.textPrimary)

            // Selection indicator
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24))
                .foregroundStyle(isSelected ? Design.Colors.primary : Design.Colors.textSecondary.opacity(0.3))
        }
        .padding(Design.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Design.Radius.md)
                .fill(Design.Colors.card)
                .overlay(
                    RoundedRectangle(cornerRadius: Design.Radius.md)
                        .stroke(isSelected ? Design.Colors.primary : Color.clear, lineWidth: 2)
                )
        )
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: Design.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(Design.Colors.primary)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Text(description)
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
            }

            Spacer()
        }
    }
}

// MARK: - Preview
#Preview {
    PaywallView(isPro: .constant(false))
}
