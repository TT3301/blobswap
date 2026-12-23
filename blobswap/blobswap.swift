import SwiftUI

@main
struct BlobswapApp: App {
    @AppStorage("onboarding.done") private var onboardingDone = false

    var body: some Scene {
        WindowGroup {
            if onboardingDone {
                ContentView()
            } else {
                OnboardingView(onComplete: { onboardingDone = true })
            }
        }
    }
}
