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

    static let searchPlaceholder = LocalizedStringResource("cellar.search.placeholder", defaultValue: "Search packages")
    static let searchPrompt = LocalizedStringResource("cellar.search.prompt", defaultValue: "Search formulae or casks")
    static let searchAction = LocalizedStringResource("cellar.search.action", defaultValue: "Search")
    static let searchEmptyDescription = LocalizedStringResource("cellar.search.empty.description", defaultValue: "Enter a keyword and press Return to search Homebrew.")

    static let installedPlaceholder = LocalizedStringResource("cellar.installed.placeholder", defaultValue: "Installed packages")
    static let installedEmptyDescription = LocalizedStringResource("cellar.installed.empty.description", defaultValue: "No installed package was found in the current Homebrew environment.")

    static let upgradesPlaceholder = LocalizedStringResource("cellar.upgrades.placeholder", defaultValue: "Available upgrades")
    static let upgradesEmptyDescription = LocalizedStringResource("cellar.upgrades.empty.description", defaultValue: "Everything is up to date right now.")

    static let packageKindFormula = LocalizedStringResource("cellar.package.kind.formula", defaultValue: "Formula")
    static let packageKindCask = LocalizedStringResource("cellar.package.kind.cask", defaultValue: "Cask")

    static let installReasonOnRequest = LocalizedStringResource("cellar.install.reason.on_request", defaultValue: "On request")
    static let installReasonDependency = LocalizedStringResource("cellar.install.reason.dependency", defaultValue: "Dependency")
    static let installReasonUnknown = LocalizedStringResource("cellar.install.reason.unknown", defaultValue: "Unknown")

    static let installAction = LocalizedStringResource("cellar.install.action", defaultValue: "Install")
    static let upgradeAction = LocalizedStringResource("cellar.upgrade.action", defaultValue: "Upgrade")
    static let refreshAction = LocalizedStringResource("cellar.refresh.action", defaultValue: "Refresh")
    static let dismissAction = LocalizedStringResource("cellar.dismiss.action", defaultValue: "OK")

    static let errorTitle = LocalizedStringResource("cellar.error.title", defaultValue: "Operation Failed")
    static let errorBrewUnavailableDescription = LocalizedStringResource("cellar.error.brew.unavailable", defaultValue: "Homebrew session is unavailable. Please verify that the brew executable can be found.")
    static let errorSearchPrefix = LocalizedStringResource("cellar.error.search.prefix", defaultValue: "Failed to search Homebrew packages.")
    static let errorInstallPrefix = LocalizedStringResource("cellar.error.install.prefix", defaultValue: "Failed to install package.")
    static let errorInstalledPrefix = LocalizedStringResource("cellar.error.installed.prefix", defaultValue: "Failed to fetch installed packages.")
    static let errorUpgradesPrefix = LocalizedStringResource("cellar.error.upgrades.prefix", defaultValue: "Failed to fetch upgradable packages.")
    static let errorUpgradePrefix = LocalizedStringResource("cellar.error.upgrade.prefix", defaultValue: "Failed to upgrade package.")
}
