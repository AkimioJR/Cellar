//
//  MainView.swift
//  Cellar
//
//  Created by 秋澪 on 2026/5/20.
//

import SwiftUI

@MainActor
struct MainView: View {
    @State private var selection: SidebarSection? = .search

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Section {
                    ForEach(SidebarSection.allCases) { item in
                        Label(item.title, systemImage: item.systemImage)
                            .tag(item)
                    }
                } header: {
                    Text(L10n.sidebarLibrary)
                }
            }
            .listStyle(.sidebar)
            .navigationTitle(L10n.appTitle)
        } detail: {
            Group {
                switch selection ?? .search {
                case .search:
                    FeaturePlaceholderView(
                        title: L10n.searchTitle,
                        description: L10n.searchPlaceholder
                    )
                case .installed:
                    FeaturePlaceholderView(
                        title: L10n.installedTitle,
                        description: L10n.installedPlaceholder
                    )
                case .upgrades:
                    FeaturePlaceholderView(
                        title: L10n.upgradesTitle,
                        description: L10n.upgradesPlaceholder
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle(selection?.title ?? L10n.searchTitle)
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 980, minHeight: 640)
    }
}

private enum SidebarSection: String, CaseIterable, Identifiable {
    case search
    case installed
    case upgrades

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .search:
            L10n.sidebarSearch
        case .installed:
            L10n.sidebarInstalled
        case .upgrades:
            L10n.sidebarUpgrades
        }
    }

    var systemImage: String {
        switch self {
        case .search:
            "magnifyingglass"
        case .installed:
            "shippingbox.fill"
        case .upgrades:
            "arrow.trianglehead.clockwise"
        }
    }
}

private struct FeaturePlaceholderView: View {
    let title: LocalizedStringResource
    let description: LocalizedStringResource

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "hammer")
        } description: {
            Text(description)
        } actions: {
            Text(L10n.comingSoon)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
