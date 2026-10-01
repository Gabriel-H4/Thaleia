//
//  MainContentView.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 7/15/26.
//

import SwiftUI

struct MainContentView: View {

    @Environment(DataModel.self) var dataModel
    
    @State private var selectedMediaItem: Media? = nil

    var body: some View {
        
        @Bindable var model = dataModel
        
        NavigationSplitView {
            List(
                selection: $model.selectedSidebarItem,
            ) {
                ForEach(SidebarCategory.allCases) { category in
                    Section(category.title) {
                        ForEach(category.items) { item in
                            NavigationLink(value: item) {
                                Label(item.title, systemImage: item.icon)
                            }
                        }
                    }
                }
            }
        } content: {
            switch model.selectedSidebarItem {
            case .localAnalyze:
                LocalMediaContentView()
            case .seerrIssues:
                Text("Seerr Issues Text")
            case .seeerrRequests:
                Text("Seerr Requests Text")
            }
        } detail: {
            MediaDetailView()
        }
        .onChange(of: model.selectedSidebarItem) {
            selectedMediaItem = nil
        }
    }
}

#Preview {
    MainContentView()
        .environment(DataModel.mock)
}
