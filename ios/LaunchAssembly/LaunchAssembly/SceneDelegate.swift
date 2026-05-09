import HotwireNative
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private lazy var navigator = Navigator(
        configuration: .init(
            name: "main",
            startLocation: Hotwire.appBaseURL.appendingPathComponent("login")
        )
    )

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        window = UIWindow(windowScene: windowScene)
        window?.backgroundColor = UIColor(red: 15/255, green: 20/255, blue: 25/255, alpha: 1) // slate-950
        window?.rootViewController = navigator.rootViewController
        navigator.rootViewController.view.backgroundColor = UIColor(red: 15/255, green: 20/255, blue: 25/255, alpha: 1)
        window?.makeKeyAndVisible()

        // Set WebView background to match while content loads
        navigator.session.webView.isOpaque = false
        navigator.session.webView.backgroundColor = UIColor(red: 15/255, green: 20/255, blue: 25/255, alpha: 1)
        navigator.session.webView.scrollView.backgroundColor = UIColor(red: 15/255, green: 20/255, blue: 25/255, alpha: 1)

        navigator.start()
    }
}
