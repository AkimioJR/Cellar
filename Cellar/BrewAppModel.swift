import BrewKit
import Combine
import Foundation

@MainActor
final class BrewAppModel: ObservableObject {
    @Published var searchQuery = ""

    @Published private(set) var searchResults: [BrewSearchItem] = []
    @Published private(set) var isSearching = false
    @Published private(set) var installingPackageIDs: Set<String> = []

    @Published private(set) var installedPackages: [InstalledPackageItem] = []
    @Published private(set) var isLoadingInstalled = false

    @Published private(set) var outdatedPackages: [OutdatedPackageItem] = []
    @Published private(set) var isLoadingUpgrades = false
    @Published private(set) var upgradingPackageIDs: Set<String> = []

    @Published var activeAlert: BrewAlert?

    private let session: BrewSession?
    private var hasLoadedInstalled = false
    private var hasLoadedUpgrades = false

    init() {
        do {
            session = try BrewSession()
        } catch {
            session = nil
            presentError(message: error.localizedDescription)
        }
    }

    func performSearch() async {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            searchResults = []
            return
        }

        guard let session else {
            presentError(message: String(localized: L10n.errorBrewUnavailableDescription))
            return
        }

        isSearching = true
        defer { isSearching = false }

        do {
            let result = try await session.search(query, for: nil)
            let formulaItems: [BrewSearchItem] = result.formulae.map { BrewSearchItem(formula: $0) }
            let caskItems: [BrewSearchItem] = result.casks.map { BrewSearchItem(cask: $0) }
            searchResults = (formulaItems + caskItems).sorted { lhs, rhs in
                if lhs.kind != rhs.kind {
                    return lhs.kind == .formula
                }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorSearchPrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func install(_ item: BrewSearchItem) async {
        guard let session else {
            presentError(message: String(localized: L10n.errorBrewUnavailableDescription))
            return
        }

        if installingPackageIDs.contains(item.id) {
            return
        }

        installingPackageIDs.insert(item.id)
        defer { installingPackageIDs.remove(item.id) }

        do {
            _ = try await session.install(item.name)
            hasLoadedInstalled = false
            await refreshInstalled()
            hasLoadedUpgrades = false
            await refreshUpgrades()
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorInstallPrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func loadInstalledIfNeeded() async {
        if hasLoadedInstalled {
            return
        }
        hasLoadedInstalled = true
        await refreshInstalled()
    }

    func loadUpgradesIfNeeded() async {
        if hasLoadedUpgrades {
            return
        }
        hasLoadedUpgrades = true
        await refreshUpgrades()
    }

    func refreshInstalled() async {
        guard let session else {
            presentError(message: String(localized: L10n.errorBrewUnavailableDescription))
            return
        }

        isLoadingInstalled = true
        defer { isLoadingInstalled = false }

        do {
            async let formulaTask = session.installedFormulae()
            async let caskTask = session.installedCasks()

            let formulae = try await formulaTask
            let casks = try await caskTask

            installedPackages = (formulae + casks)
                .map(InstalledPackageItem.init(package:))
                .sorted { lhs, rhs in
                    if lhs.kind != rhs.kind {
                        return lhs.kind == .formula
                    }
                    return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
                }
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorInstalledPrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func refreshUpgrades() async {
        guard let session else {
            presentError(message: String(localized: L10n.errorBrewUnavailableDescription))
            return
        }

        isLoadingUpgrades = true
        defer { isLoadingUpgrades = false }

        do {
            let packages = try await session.outdated()
            outdatedPackages = packages
                .map(OutdatedPackageItem.init(package:))
                .sorted { lhs, rhs in
                    if lhs.kind != rhs.kind {
                        return lhs.kind == .formula
                    }
                    return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
                }
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorUpgradesPrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func upgrade(_ item: OutdatedPackageItem) async {
        guard let session else {
            presentError(message: String(localized: L10n.errorBrewUnavailableDescription))
            return
        }

        if upgradingPackageIDs.contains(item.id) {
            return
        }

        upgradingPackageIDs.insert(item.id)
        defer { upgradingPackageIDs.remove(item.id) }

        do {
            _ = try await session.upgrade(item.name)
            await refreshUpgrades()
            hasLoadedInstalled = false
            await refreshInstalled()
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorUpgradePrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func isInstalling(_ item: BrewSearchItem) -> Bool {
        installingPackageIDs.contains(item.id)
    }

    func isUpgrading(_ item: OutdatedPackageItem) -> Bool {
        upgradingPackageIDs.contains(item.id)
    }

    private func presentError(message: String) {
        activeAlert = BrewAlert(
            title: String(localized: L10n.errorTitle),
            message: message
        )
    }
}

struct BrewAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

struct BrewSearchItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let displayName: String
    let description: String?
    let version: String?
    let kind: BrewPackageKind

    init(formula: BrewFormulaInfo) {
        let canonicalName = formula.name
        id = "\(BrewPackageKind.formula.rawValue):\(canonicalName)"
        name = canonicalName
        displayName = formula.fullName ?? canonicalName
        description = formula.desc
        version = formula.versions?.stable
        kind = .formula
    }

    init(cask: BrewCaskInfo) {
        let canonicalName = cask.token
        id = "\(BrewPackageKind.cask.rawValue):\(canonicalName)"
        name = canonicalName
        displayName = cask.fullToken ?? canonicalName
        description = cask.desc
        version = cask.version
        kind = .cask
    }
}

struct InstalledPackageItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let version: String
    let kind: BrewPackageKind
    let installReason: BrewInstallReason?

    init(package: BrewInstalledPackage) {
        id = "\(package.kind.rawValue):\(package.name)"
        name = package.name
        version = package.version
        kind = package.kind
        installReason = package.installReason
    }
}

struct OutdatedPackageItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let installedVersions: [String]
    let currentVersion: String
    let kind: BrewPackageKind

    var installedVersionText: String {
        installedVersions.joined(separator: ", ")
    }

    init(package: BrewOutdatedPackage) {
        id = "\(package.kind.rawValue):\(package.name)"
        name = package.name
        installedVersions = package.installedVersions
        currentVersion = package.currentVersion
        kind = package.kind
    }
}
