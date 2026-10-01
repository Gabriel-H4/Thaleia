//
//  LocalMediaContentView.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 7/22/26.
//

import SwiftUI

struct LocalMediaContentView: View {

    @Environment(DataModel.self) var dataModel

    var body: some View {
        
        @Bindable var model = dataModel
        
        ScrollView {
            if model.selectedDirectory != nil {
                MediaCardGridView()
            } else {
                Button("LocalMediaContentView.filePickerButton.title") {
                    model.isShowingFilePicker = true
                }
                .padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    if let path = model.selectedDirectory {
                        path.stopAccessingSecurityScopedResource()
                        model.selectedMediaItem = nil
                        model.discoveredMedia = []
                    }
                    model.isShowingFilePicker = true
                } label: {
                    Label(
                        "LocalMediaContentView.filePickerButton.title",
                        systemImage: "folder.badge.plus"
                    )
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    if let path = model.selectedDirectory {
                        model.selectedMediaItem = nil
                        Task {
                            for await itemPath in Media.enumerate(at: path) {
                                let newItem = Media(at: itemPath)
                                model.discoveredMedia.append(newItem)
                            }
                        }
                    }
                } label: {
                    Label(
                        "LocalMediaContentView.refreshButton.title",
                        systemImage: "arrow.clockwise"
                    )
                }
                .disabled(model.selectedDirectory == nil)
            }
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    print("Filter button clicked")
                } label: {
                    Label(
                        "LocalMediaContentView.filterButton.title",
                        systemImage: "line.3.horizontal.decrease.circle"
                    )
                }
                .disabled(model.selectedDirectory == nil)
            }
        }
        .fileImporter(
            isPresented: $model.isShowingFilePicker,
            allowedContentTypes: [.directory, .folder],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let files):
                if let firstPath = files.first {
                    model.selectedDirectory = firstPath
                    Task {
                        for await path in Media.enumerate(at: firstPath) {
                            let newItem = Media(at: path)
                            model.discoveredMedia.append(newItem)
                        }
                    }
                }
            case .failure(let failure):
                print(
                    "LocalMediaContentView.FileImporter Failure - \(failure.localizedDescription)"
                )
            }
        } onCancellation: {
            print("LocalMediaContentView.FileImporter - User Cancelled.")
        }
        .onDisappear {
            if let path = model.selectedDirectory {
                path.stopAccessingSecurityScopedResource()
            }
        }
    }
}

#Preview {
    LocalMediaContentView()
        .environment(DataModel.mock)
}
