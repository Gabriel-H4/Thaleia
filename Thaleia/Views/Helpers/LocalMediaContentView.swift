//
//  LocalMediaContentView.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 7/22/26.
//

import SwiftUI

struct LocalMediaContentView: View {

    @Binding var selectedMediaItem: Media?

    @State private var isShowingFilePicker: Bool = false
    @State private var localPath: URL? = nil
    @State private var discoveredMedia: [Media] = []

    var body: some View {
        ScrollView {
            if localPath != nil {
                MediaCardGridView(
                    media: $discoveredMedia,
                    selectedMediaItem: $selectedMediaItem
                )
            } else {
                Button("LocalMediaContentView.filePickerButton.title") {
                    self.isShowingFilePicker = true
                }
                .padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    if let pathURL = localPath {
                        pathURL.stopAccessingSecurityScopedResource()
                        selectedMediaItem = nil
                        discoveredMedia = []
                    }
                    self.isShowingFilePicker = true
                } label: {
                    Label(
                        "LocalMediaContentView.filePickerButton.title",
                        systemImage: "folder.badge.plus"
                    )
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    if let pathURL = localPath {
                        selectedMediaItem = nil
                        Task {
                            for await path in Media.enumerate(at: pathURL) {
                                let newItem = Media(at: path)
                                discoveredMedia.append(newItem)
                            }
                        }
                    }
                } label: {
                    Label(
                        "LocalMediaContentView.refreshButton.title",
                        systemImage: "arrow.clockwise"
                    )
                }
                .disabled(localPath == nil)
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
                .disabled(localPath == nil)
            }
        }
        .fileImporter(
            isPresented: $isShowingFilePicker,
            allowedContentTypes: [.directory, .folder],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let files):
                if let firstPath = files.first {
                    localPath = firstPath
                    Task {
                        for await path in Media.enumerate(at: firstPath) {
                            let newItem = Media(at: path)
                            discoveredMedia.append(newItem)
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
            if let path = localPath {
                path.stopAccessingSecurityScopedResource()
            }
        }
    }
}

#Preview {
    LocalMediaContentView(
        selectedMediaItem: Binding.constant(nil)
    )
}
