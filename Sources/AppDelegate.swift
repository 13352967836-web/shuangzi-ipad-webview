import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = UIColor(red: 0.66, green: 0.78, blue: 1.0, alpha: 1.0)
        let root = WebViewController()
        window.rootViewController = root
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
