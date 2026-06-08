//
//  SceneDelegate.swift
//  AccountBook
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        BillRepository.shared.seedDefaultCategoriesIfNeeded()

        let window = UIWindow(windowScene: windowScene)
        let tabBar = UITabBarController()

        let billNav = UINavigationController(rootViewController: BillHomeViewController())
        billNav.tabBarItem = UITabBarItem(title: "账单", image: UIImage(systemName: "list.bullet.rectangle"), tag: 0)

        let statsNav = UINavigationController(rootViewController: StatisticsViewController())
        statsNav.tabBarItem = UITabBarItem(title: "统计", image: UIImage(systemName: "chart.pie"), tag: 1)

        tabBar.viewControllers = [billNav, statsNav]
        tabBar.tabBar.tintColor = .systemBlue

        window.rootViewController = tabBar
        window.makeKeyAndVisible()
        self.window = window
    }
}
