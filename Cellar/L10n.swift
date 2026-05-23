import SwiftUI

enum L10n {
    static let appTitle = LocalizedStringResource("cellar.app.title", defaultValue: "Cellar")

    static let sidebarLibrary = LocalizedStringResource("cellar.sidebar.library", defaultValue: "Library")
    static let sidebarSearch = LocalizedStringResource("cellar.sidebar.search", defaultValue: "Search")
    static let sidebarInstalled = LocalizedStringResource("cellar.sidebar.installed", defaultValue: "Installed")
    static let sidebarUpgrades = LocalizedStringResource("cellar.sidebar.upgrades", defaultValue: "Upgrades")

    static let searchTitle = LocalizedStringResource("cellar.search.title", defaultValue: "Search Packages")
    static let installedTitle = LocalizedStringResource("cellar.installed.title", defaultValue: "Installed Packages")
    static let upgradesTitle = LocalizedStringResource("cellar.upgrades.title", defaultValue: "Available Upgrades")

    static let searchPlaceholder = LocalizedStringResource("cellar.search.placeholder", defaultValue: "Search formulae or casks")
    static let installedPlaceholder = LocalizedStringResource("cellar.installed.placeholder", defaultValue: "Installed packages will appear here")
    static let upgradesPlaceholder = LocalizedStringResource("cellar.upgrades.placeholder", defaultValue: "Packages with updates will appear here")

    static let comingSoon = LocalizedStringResource("cellar.common.coming_soon", defaultValue: "Coming soon")
}
