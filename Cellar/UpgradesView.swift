import BrewKit
import SwiftUI

struct UpgradesView: View {
    @ObservedObject var model: BrewAppModel

    var body: some View {
        List {
            if model.isLoadingUpgrades {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            } else {
                ForEach(model.outdatedPackages) { item in
                    OutdatedPackageRow(item: item) {
                        Task {
                            await model.upgrade(item)
                        }
                    }
                    .disabled(model.isUpgrading(item))
                }
            }
        }
        .overlay {
            if !model.isLoadingUpgrades && model.outdatedPackages.isEmpty {
                ContentUnavailableView(
                    L10n.upgradesPlaceholder,
                    systemImage: "arrow.trianglehead.clockwise",
                    description: Text(L10n.upgradesEmptyDescription)
                )
            }
        }
        .task {
            await model.loadUpgradesIfNeeded()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task {
                        await model.refreshUpgrades()
                    }
                } label: {
                    if model.isLoadingUpgrades {
                        ProgressView()
                    } else {
                        Label(L10n.refreshAction, systemImage: "arrow.clockwise")
                    }
                }
                .disabled(model.isLoadingUpgrades)
            }
        }
    }
}

private struct OutdatedPackageRow: View {
    let item: OutdatedPackageItem
    let upgradeAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)

                Text("\(item.installedVersionText) → \(item.currentVersion)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(item.kindDisplayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.quaternary, in: Capsule())
            }

            Spacer(minLength: 12)

            Button(action: upgradeAction) {
                Text(L10n.upgradeAction)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 4)
    }
}

private extension OutdatedPackageItem {
    var kindDisplayName: LocalizedStringResource {
        switch kind {
        case .formula:
            L10n.packageKindFormula
        case .cask:
            L10n.packageKindCask
        }
    }
}
