//
//  SceneDelegate.swift
//  AccountBookClip
//

import UIKit

// MARK: - App Clip 唤起地址解析

/// 与 `https://jiehua.com/accountbookclip` 及可选 query 对应的解析结果
struct AccountBookClipInvocation: Equatable {
    /// 完整唤起 URL
    let url: URL
    /// 路径，例如 `/accountbookclip` 或 `/accountbookclip/xxx`
    let path: String
    /// URL 查询参数（`?a=1&b=2`）
    let queryParameters: [String: String]
}

enum AccountBookClipURLParser {

    private static let allowedHosts: Set<String> = ["jiehua.com", "www.jiehua.com"]
    private static let expectedPath = "/accountbookclip"

    /// 解析 App Clip 唤起 URL；host 须为 jiehua.com（或 www），path 须为 `/accountbookclip` 或其子路径
    static func parse(_ url: URL) -> AccountBookClipInvocation? {
        guard let host = url.host?.lowercased(), allowedHosts.contains(host) else { return nil }
        let path = url.path
        guard path == expectedPath || path.hasPrefix(expectedPath + "/") else { return nil }
        var query: [String: String] = [:]
        if let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems {
            for item in items {
                if let value = item.value {
                    query[item.name] = value
                }
            }
        }
        return AccountBookClipInvocation(url: url, path: path, queryParameters: query)
    }
}

/// 供界面或其它模块读取最近一次成功解析的唤起上下文（需在主线程读写）
enum AccountBookClipInvocationStorage {
    static var latest: AccountBookClipInvocation?
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard scene is UIWindowScene else { return }
        consumeInvocation(from: connectionOptions)
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        processInvocationURL(url)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else { return }
        processInvocationURL(url)
    }

    private func consumeInvocation(from options: UIScene.ConnectionOptions) {
        if let url = options.urlContexts.first?.url {
            processInvocationURL(url)
            return
        }
        for activity in options.userActivities where activity.activityType == NSUserActivityTypeBrowsingWeb {
            if let url = activity.webpageURL {
                processInvocationURL(url)
                return
            }
        }
    }

    private func processInvocationURL(_ url: URL) {
        guard let invocation = AccountBookClipURLParser.parse(url) else { return }
        AccountBookClipInvocationStorage.latest = invocation
        NotificationCenter.default.post(name: .accountBookClipDidReceiveInvocation, object: invocation)
    }

    func sceneDidDisconnect(_ scene: UIScene) {}

    func sceneDidBecomeActive(_ scene: UIScene) {}

    func sceneWillResignActive(_ scene: UIScene) {}

    func sceneWillEnterForeground(_ scene: UIScene) {}

    func sceneDidEnterBackground(_ scene: UIScene) {}
}

extension Notification.Name {
    static let accountBookClipDidReceiveInvocation = Notification.Name("AccountBookClipDidReceiveInvocation")
}
