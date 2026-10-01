//
//  Media.swift
//  Thaleia
//
//  Created by Gabriel Hassebrock on 7/15/26.
//

import AVFoundation
import Foundation
import OSLog

struct Media: Equatable, Loggable, Identifiable {

    static let logger: Logger = Logger(category: "Media")

    let id: UUID
    let fileURL: URL

    let fileLocalizedName: String?
    let fileContentType: String?
    let fileByteSize: Int?
    let filePermissions: [FilePermission]

    let underlyingAsset: AVAsset

    @MainActor
    private init(
        path filePath: URL = URL(filePath: "file://path/to/mock.file")!,
        name localizedName: String = "Mock File",
        type contentType: String = "mock/file",
        size byteSize: Int = 0,
        permissions filePermissions: [FilePermission] = FilePermission.create(
            readable: false,
            writable: false,
            executable: false
        )
    ) {
        self.id = UUID()
        self.fileURL = filePath
        self.fileLocalizedName = localizedName
        self.fileContentType = contentType
        self.fileByteSize = byteSize
        self.filePermissions = filePermissions
        self.underlyingAsset = AVURLAsset(url: filePath)
    }

    init(at path: URL) {

        defer {
            path.stopAccessingSecurityScopedResource()
        }

        self.id = UUID()
        self.fileURL = path
        self.underlyingAsset = AVURLAsset(url: path)

        let resourceKeys: Set<URLResourceKey> = [
            .contentTypeKey,
            .fileSizeKey,
            .isDirectoryKey,
            .isExecutableKey,
            .isReadableKey,
            .isWritableKey,
            .localizedNameKey,
        ]

        guard
            let resourceValues = try? path.resourceValues(
                forKeys: resourceKeys
            ), let isDirectory = resourceValues.isDirectory
        else {
            self.fileLocalizedName = nil
            self.fileContentType = nil
            self.fileByteSize = nil
            self.filePermissions = []
            return
        }

        guard !isDirectory else {
            self.fileLocalizedName = nil
            self.fileContentType = nil
            self.fileByteSize = nil
            self.filePermissions = []
            return
        }

        self.fileLocalizedName = resourceValues.localizedName
        self.fileContentType =
            resourceValues.contentType?.localizedDescription
            ?? resourceValues.contentType?.identifier
        self.fileByteSize = resourceValues.fileSize
        self.filePermissions =
            FilePermission
            .create(
                readable: resourceValues.isReadable ?? false,
                writable: resourceValues.isWritable ?? false,
                executable: resourceValues.isExecutable ?? false
            )
    }
}

extension Media {
    static func enumerate(at path: URL) -> AsyncStream<URL> {
        AsyncStream<URL> { continuation in
            Task {
                guard path.startAccessingSecurityScopedResource() else {
                    Media.logger
                        .warning(
                            "\(#file).\(#function) could not access the Media at path \(path.absoluteString)"
                        )
                    continuation.finish()
                    return
                }

                defer {
                    path.stopAccessingSecurityScopedResource()
                }

                let resourceKeys: Set<URLResourceKey> = [
                    .contentTypeKey,
                    .fileSizeKey,
                    .isDirectoryKey,
                    .isExecutableKey,
                    .isReadableKey,
                    .isWritableKey,
                    .localizedNameKey,
                ]

                guard
                    let directoryEnumerator = FileManager.default.enumerator(
                        at: path,
                        includingPropertiesForKeys: Array(resourceKeys),
                        options: [.skipsHiddenFiles, .skipsPackageDescendants]
                    )
                else {
                    Media.logger
                        .warning(
                            "\(#file).\(#function) Unable to create the directoryEnumerator"
                        )
                    continuation.finish()
                    return
                }

                while case let fileURL as URL = directoryEnumerator.nextObject()
                {
                    guard
                        let resourceValues = try? fileURL.resourceValues(
                            forKeys: resourceKeys
                        ), let isDirectory = resourceValues.isDirectory
                    else {
                        Media.logger
                            .warning(
                                "\(#file).\(#function) Unable to retreive resource values and determine if \(fileURL.path()) is a directory. Skipping file."
                            )
                        return
                    }

                    if !isDirectory {
                        continuation.yield(fileURL)
                    }
                }
            }
        }

    }

    static func create(from path: URL) -> [Media] {

        var mediaItems: [Media] = []

        guard path.startAccessingSecurityScopedResource() else {
            Media.logger
                .warning(
                    "Could not access media at path \(path.absoluteString) - returning \(mediaItems.count, privacy: .public) items"
                )
            return mediaItems
        }

        let resourceKeys: Set<URLResourceKey> = [
            .isDirectoryKey
        ]

        guard
            let directoryEnumerator = FileManager().enumerator(
                at: path,
                includingPropertiesForKeys: Array(resourceKeys),
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            )
        else {
            Media.logger.error(
                "\(#function) - Unable to create enumerator, returning \(mediaItems.count) items"
            )
            path.stopAccessingSecurityScopedResource()
            return mediaItems
        }

        for case let fileURL as URL in directoryEnumerator {
            guard
                let resourceValues = try? fileURL.resourceValues(
                    forKeys: resourceKeys
                ),
                let isDirectory = resourceValues.isDirectory
            else {
                Media.logger.warning(
                    "\(#function) - Unable to retrieve resource values and determine if \(fileURL.path) is a directory. Skipping file."
                )
                continue
            }

            if isDirectory {
                continue
            } else {
                mediaItems.append(Media(at: fileURL))
            }
        }

        return mediaItems

    }
    
    @MainActor
    static let mock = Media()
}
