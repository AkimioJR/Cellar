import BrewKit
import SwiftUI

struct InstalledPackagesView: View {
    @ObservedObject var model: BrewAppModel

    var body: some View {
        List {
            if model.isLoadingInstalled {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            } else {
                let formulaItems = model.installedPackages.filter { $0.kind == .formula }
                let caskItems = model.installedPackages.filter { $0.kind == .cask }

                if !formulaItems.isEmpty {
                    Section {
                        ForEach(formulaItems) { item in
                            InstalledPackageRow(item: item)
                        }
                    } header: {
                        Text(L10n.packageKindFormula)
                    }
                }

                if !caskItems.isEmpty {
                    Section {
                        ForEach(caskItems) { item in
                            InstalledPackageRow(item: item)
                        }
                    } header: {
                        Text(L10n.packageKindCask)
                    }
                }
            }
        }
        .overlay {
            if !model.isLoadingInstalled && model.installedPackages.isEmpty {
                ContentUnavailableView(
                    L10n.installedPlaceholder,
                    systemImage: "shippingbox",
                    description: Text(L10n.installedEmptyDescription)
                )
            }
        }
        .task {
            await model.loadInstalledIfNeeded()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task {
                        await model.refreshInstalled()
                    }
                } label: {
                    if model.isLoadingInstalled {
                        ProgressView()
                    } else {
                        Label(L10n.refreshAction, systemImage: "arrow.clockwise")
                    }
                }
                .disabled(model.isLoadingInstalled)
            }
        }
    }
}

private struct InstalledPackageRow: View {
    let item: InstalledPackageItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.name)
                .font(.headline)

            HStack(spacing: 8) {
                Text(item.version)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let reasonLabel = item.installReasonLabel {
                    Text(reasonLabel)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.quaternary, in: Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private extension InstalledPackageItem {
    var installReasonLabel: LocalizedStringResource? {
        guard let installReason else {
            return nil
        }

        switch installReason {
        case .onRequest:
            return L10n.installReasonOnRequest
        case .dependency:
            return L10n.installReasonDependency
        case .unknown:
            return L10n.installReasonUnknown
        }
    }
}
