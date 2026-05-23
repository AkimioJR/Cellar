import BrewKit
import Combine
import Foundation

@MainActor
final class BrewAppModel: ObservableObject {
    @Published var searchQuery = ""

    @Published private(set) var searchResults: [BrewSearchItem] = []
    @Published private(set) var isSearching = false
    @Published private(set) var installingPackageIDs: Set<String> = []
    @Published var activeAlert: BrewAlert?

    private let session: BrewSession?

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
        } catch {
            presentError(
                message:
                    "\(String(localized: L10n.errorInstallPrefix))\n\(error.localizedDescription)"
            )
        }
    }

    func isInstalling(_ item: BrewSearchItem) -> Bool {
        installingPackageIDs.contains(item.id)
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
