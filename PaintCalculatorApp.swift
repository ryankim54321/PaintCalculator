import SwiftUI
import SwiftData

@main
struct PaintCalculatorApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // TEMP: Set to true to preview app icons
    private let previewIcons = false

    var body: some Scene {
        WindowGroup {
            if previewIcons {
                AppIconExportView()
            } else if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
        .modelContainer(for: [PaintProject.self])
    }
}
