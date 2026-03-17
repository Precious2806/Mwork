import UIKit

enum AppAppearance {

    static func apply() {

        // MARK: Navigation Bar
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = Theme.brandBackground
        navAppearance.shadowColor = .clear

        navAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 20, weight: .bold)
        ]

        let navBar = UINavigationBar.appearance()
        navBar.standardAppearance = navAppearance
        navBar.scrollEdgeAppearance = navAppearance
        navBar.compactAppearance = navAppearance
        navBar.tintColor = Theme.brandOrange
        navBar.prefersLargeTitles = false

        navBar.isTranslucent = false


        // MARK: Tab Bar
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = Theme.brandBackground
        tabAppearance.shadowColor = .clear

        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabAppearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = tabAppearance
        }
        tabBar.tintColor = Theme.brandOrange
        tabBar.unselectedItemTintColor = .systemGray

        tabBar.isTranslucent = false
    }
}
