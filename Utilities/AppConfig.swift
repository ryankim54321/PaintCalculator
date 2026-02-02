import Foundation

// MARK: - App Configuration
// Central place for app URLs and constants

enum AppConfig {
    // MARK: - URLs
    static let githubUsername = "ryankim54321"
    static let repoName = "PaintCalculator"

    static var privacyPolicyURL: URL {
        URL(string: "https://github.com/\(githubUsername)/\(repoName)/blob/main/docs/privacy-policy.md")!
    }

    static var termsOfUseURL: URL {
        URL(string: "https://github.com/\(githubUsername)/\(repoName)/blob/main/docs/terms-of-use.md")!
    }

    static var supportURL: URL {
        URL(string: "https://github.com/\(githubUsername)/\(repoName)/issues")!
    }

    // MARK: - App Info
    static let appVersion = "1.0"
    static let supportEmail = "ryandeveloperscience@gmail.com"

    // MARK: - App Store
    static let appStoreId = "XXXXXXXXXX" // TODO: Update after App Store submission
    static var appStoreURL: URL {
        URL(string: "https://apps.apple.com/app/id\(appStoreId)")!
    }
    static var writeReviewURL: URL {
        URL(string: "https://apps.apple.com/app/id\(appStoreId)?action=write-review")!
    }

    // MARK: - StoreKit Product IDs
    enum ProductIDs {
        static let monthlyPro = "com.ryankim.paintcalculator.pro.monthly"
        static let lifetimePro = "com.ryankim.paintcalculator.pro.lifetime"
    }
}
