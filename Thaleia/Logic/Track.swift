//
//  Track.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 9/4/26.
//

import AVFoundation
import Foundation

struct Track: Identifiable {

    let id: UUID = UUID()
    let underlyingAsset: AVAssetTrack
    let isEnabled: Bool
    let dimensions: CGSize?
    let bitrate: Float?

    var type: AVMediaType {
        self.underlyingAsset.mediaType
    }

    init(from track: AVAssetTrack) async {
        self.underlyingAsset = track
        self.isEnabled = (try? await track.load(.isEnabled)) ?? false
        self.dimensions = (try? await track.load(.naturalSize))
        self.bitrate = (try? await track.load(.estimatedDataRate))
    }

    static func create(from tracks: [AVAssetTrack]) async -> [Track] {
        var result: [Track] = []
        for track in tracks {
            result.append(await Track(from: track))
        }
        return result
    }
}
