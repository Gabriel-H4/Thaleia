//
//  DataModel.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 9/3/26.
//

import Foundation
import SwiftUI

@Observable
final class DataModel {
    var selectedSidebarItem: SidebarItem =
        SidebarCategory.main.items.first ?? SidebarItem.localAnalyze
    
    var isShowingFilePicker: Bool = false
    var selectedDirectory: URL? = nil
    var discoveredMedia: [Media] = []
    var selectedMediaItem: Media? = nil

    init() {}
    
    @MainActor
    private init(
        selectedSidebarItem: SidebarItem = .localAnalyze,
        selectedDirectory: URL = URL(filePath: "")!,
        discoveredMedia: [Media] = [],
        selectedMediaItem: Media = Media.mock
    ) {
        self.selectedSidebarItem = selectedSidebarItem
        self.selectedDirectory = selectedDirectory
        self.discoveredMedia = discoveredMedia
        self.selectedMediaItem = selectedMediaItem
    }
    
    @MainActor
    static let mock = DataModel()
}
