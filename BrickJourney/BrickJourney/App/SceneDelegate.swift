import UIKit
import AppTrackingTransparency

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    /// 中间控制器：持有共享状态并内嵌游戏内容，作为后续扩展功能的入口。
    private var rootViewController: RootViewController?

    /// scene 接入时创建窗口，并把 RootViewController 设为根控制器。
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let root = RootViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()

        self.window = window
        self.rootViewController = root
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
//        rootViewController?.handleBecomeActive()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
//        rootViewController?.handleResignActive()
    }
}
