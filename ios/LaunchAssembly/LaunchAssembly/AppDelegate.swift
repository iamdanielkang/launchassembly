import HotwireNative
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureHotwire()
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_  application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    private func configureHotwire() {
        // Load path configuration from local fallback and remote server
        Hotwire.loadPathConfiguration(from: [
            .file(Bundle.main.url(forResource: "path-configuration", withExtension: "json")!),
            .server(Hotwire.appBaseURL.appendingPathComponent("hotwire_native/v1/ios/path_configuration"))
        ])

        // Custom user agent prefix for Rails-side detection
        Hotwire.config.applicationUserAgentPrefix = "LaunchAssembly;"

        // Show a Done button on modally presented screens
        Hotwire.config.showDoneButtonOnModals = true

        #if DEBUG
        Hotwire.config.debugLoggingEnabled = true
        #endif
    }
}
