//
//  MediaDetailView.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 8/2/26.
//

import AVFoundation
import SwiftUI

struct MediaDetailView: View {
    
    @Environment(DataModel.self) var dataModel

    @State private var tracks: [Track] = []

    private var status: String {
        if let media = dataModel.selectedMediaItem {
            switch media.underlyingAsset.status(of: .tracks) {
            case .loading:
                return String(localized: "MediaDetailView.status.loading")
            case .loaded:
                return String(localized: "MediaDetailView.status.loaded")
            case .notYetLoaded:
                return String(localized: "MediaDetailView.status.notYetLoaded")
            case .failed(_):
                return String(localized: "MediaDetailView.status.failed")
            }
        }
        return String(localized: "MediaDetailView.status.nilMedia")
    }

    var body: some View {
        
        @Bindable var model = dataModel
        
        if let media = model.selectedMediaItem {
            List {
                Text(
                    media.fileLocalizedName
                        ?? "MediaDetailView.media.noLocalizedName"
                )
                .font(.title)
                Text(status)
                    .bold()

                Section {
                    Label(
                        media.id.uuidString,
                        systemImage: "person.text.rectangle"
                    )
                    Label(media.fileURL.formatted(.url), systemImage: "folder")
                        .contextMenu {
                            Button {
                                NSWorkspace.shared.activateFileViewerSelecting([
                                    media.fileURL
                                ])
                            } label: {
                                Label(
                                    "MediaDetailView.media.openInFinder",
                                    systemImage: "finder"
                                )
                            }
                        }
                    Label(
                        media.fileContentType
                            ?? "MediaDetailView.media.noContentType",
                        systemImage: "document"
                    )
                    Label(
                        ByteCountFormatter
                            .string(
                                fromByteCount: Int64(
                                    media.fileByteSize ?? 0
                                ),
                                countStyle: .file
                            ),
                        systemImage: "externaldrive"
                    )
                    HStack {
                        ForEach(media.filePermissions) { permission in
                            Label(
                                permission.title,
                                systemImage: permission.icon
                            )
                            .symbolVariant(permission.iconVariant)
                            if media.filePermissions.firstIndex(of: permission)
                                ?? 0 < media.filePermissions.count - 1
                            {
                                Divider()
                            }
                        }
                    }
                } header: {
                    Text("MediaDetailView.FileMetadata.title")
                }

                if !tracks.isEmpty {
                    Section {
                        Text("MediaDetailView.Tracks.noMetadataWarning")
                        ForEach(tracks) { track in
                            DisclosureGroup {
                                Toggle(
                                    "MediaDetailView.Track.isEnabled",
                                    isOn: Binding.constant(track.isEnabled)
                                )
                                .toggleStyle(.checkbox)
                                //.disabled(true)
                                Label(
                                    "MediaDetailView.Track.isOptimized",
                                    systemImage: "network"
                                )

                                if track.type == .audio {
                                    Section {
                                        Text("Audio Info")
                                        Label(
                                            "MediaDetailView.Track.bitrate",
                                            systemImage:
                                                "circle.bottomrighthalf.pattern.checkered"
                                        )
                                    }
                                }

                                if track.type == .video {
                                    Section {
                                        if let dimensions = track.dimensions {
                                            Label(
                                                dimensions.debugDescription,
                                                systemImage: "aspectratio"
                                            )
                                        } else {
                                            Label(
                                                "MediaDetailView.Track.dimensions",
                                                systemImage: "aspectratio"
                                            )
                                        }
                                        if let bitrate = track.bitrate {
                                            Label(
                                                ByteCountFormatter
                                                    .string(
                                                        from: .init(
                                                            value: Double(
                                                                bitrate
                                                            ),
                                                            unit: .bits
                                                        ),
                                                        countStyle: .file
                                                    ),
                                                systemImage: "circle.bottomrighthalf.pattern.checkered"
                                            )
                                        }
                                            else {
                                            Label(
                                                "MediaDetailView.Track.bitrate",
                                                systemImage:
                                                    "circle.bottomrighthalf.pattern.checkered"
                                            )
                                        }
                                    }
                                }

                            } label: {
                                Label(
                                    track.type.title,
                                    systemImage: track.type.icon
                                )
                            }

                        }
                    } header: {
                        Text("MediaDetailView.Tracks.title")
                    }
                }
            }
            .onAppear {
                refreshTracks()
            }
            .onChange(of: media) {
                refreshTracks()
            }
            .toolbar {
                ToolbarItem {
                    Button {
                        refreshTracks()
                    } label: {
                        Label(
                            "Refresh",
                            systemImage: "arrow.clockwise.circle.fill"
                        )
                    }
                }
            }
        } else {
            Text("MediaDetailView.noSelection.text")
        }
    }

    private func refreshTracks() {
        if let media = dataModel.selectedMediaItem {
            self.tracks = []
            Task {
                if let tracks = try? (await media.underlyingAsset.load(.tracks))
                {
                    self.tracks = await Track.create(from: tracks)
                }
            }
        } else {
            print("Binding<Media> was nil for refreshTracks()")
        }
    }
}

#Preview {
    MediaDetailView()
        .environment(DataModel.mock)
}
