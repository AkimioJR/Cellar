import BrewKit
import SwiftUI

struct SearchPackagesView: View {
    @ObservedObject var model: BrewAppModel

    var body: some View {
        List {
            ForEach(model.searchResults) { item in
                SearchResultRow(item: item) {
                    Task {
                        await model.install(item)
                    }
                }
                .disabled(model.isInstalling(item))
            }
        }
        .overlay {
            if model.searchResults.isEmpty {
                ContentUnavailableView(
                    L10n.searchPlaceholder,
                    systemImage: "magnifyingglass",
                    description: Text(L10n.searchEmptyDescription)
                )
            }
        }
        .searchable(text: $model.searchQuery, prompt: Text(L10n.searchPrompt))
        .onSubmit(of: .search) {
            Task {
                await model.performSearch()
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task {
                        await model.performSearch()
                    }
                } label: {
                    if model.isSearching {
                        ProgressView()
                    } else {
                        Label(L10n.searchAction, systemImage: "magnifyingglass")
                    }
                }
                .disabled(model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || model.isSearching)
            }
        }
    }
}

private struct SearchResultRow: View {
    let item: BrewSearchItem
    let installAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.displayName)
                    .font(.headline)

                if let description = item.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    Text(item.kindDisplayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.quaternary, in: Capsule())

                    if let version = item.version, !version.isEmpty {
                        Text(version)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 12)

            Button(action: installAction) {
                Text(L10n.installAction)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 4)
    }
}

private extension BrewSearchItem {
    var kindDisplayName: LocalizedStringResource {
        switch kind {
        case .formula:
            L10n.packageKindFormula
        case .cask:
            L10n.packageKindCask
        }
    }
}
