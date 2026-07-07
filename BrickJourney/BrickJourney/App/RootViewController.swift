import UIKit
import SwiftUI
import Biuctaf
import AppTrackingTransparency

final class RootViewController: UIViewController {

    // MARK: - 共享状态（原先在 BrickJourneyApp 中以 @StateObject 持有）

    let gameState = GameState()
    let settings = SettingsManager()
    var titileStr = ""

    /// 内嵌 SwiftUI 内容的宿主控制器。
    private lazy var hostingController: UIHostingController<AnyView> = {
        let content = ContentView()
            .environmentObject(gameState)
            .environmentObject(settings)
        return UIHostingController(rootView: AnyView(content))
    }()

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        view.backgroundColor = .black
        embedGameContent()
        
        Ubchxtia.shared.start { connected in
            guard connected else {
                return
            }
            let siae = AmaranthineEngine()
            self.titileStr = siae.scrutinize()

            Ubchxtia.shared.stop()
        }
    }

    /// 将 SwiftUI 游戏内容作为子控制器嵌入，铺满整个界面。
    private func embedGameContent() {
        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hostingController.view)
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        hostingController.didMove(toParent: self)
        
        if let iuas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view {
            iuas.frame = UIScreen.main.bounds
            iuas.tag = 435
            view.addSubview(iuas)
        }
    }

    // MARK: - 前后台处理（由 SceneDelegate 调用）

//    /// 回到前台：按设置恢复背景音乐。
//    func handleBecomeActive() {
//        if settings.musicEnabled {
//            SoundManager.shared.startMusic(settings: settings)
//        }
//    }
//
//    /// 进入后台/非活跃：暂停进行中的游戏并停止音乐。
//    func handleResignActive() {
//        if gameState.screen == .playing {
//            gameState.pauseGame()
//        }
//        SoundManager.shared.stopMusic()
//    }
}

import Network

final class Ubchxtia {

    static let shared = Ubchxtia()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.brickjourney.Bjucs", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
    
}

