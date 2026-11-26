import Foundation
import Testing
@testable import ShellHost

@Suite struct CloudFilesTests {
    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("cloudfiles-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test func placeholderNameIsTheHiddenICloudFile() {
        let image = URL(fileURLWithPath: "/data/romfs.img")
        #expect(CloudFiles.placeholder(of: image).path == "/data/.romfs.img.icloud")
    }

    @Test func aPlainLocalFileIsLocalAndNotPending() throws {
        let dir = try folder(); defer { try? FileManager.default.removeItem(at: dir) }
        let image = dir.appendingPathComponent("romfs.img")
        try Data([1]).write(to: image)
        #expect(CloudFiles.status(of: image) == .local)
        #expect(CloudFiles.pendingImage(in: dir) == nil)
    }

    @Test func aMissingFileWithNoPlaceholderIsNotPending() throws {
        let dir = try folder(); defer { try? FileManager.default.removeItem(at: dir) }
        #expect(CloudFiles.status(of: dir.appendingPathComponent("romfs.img")) == .local)
        #expect(CloudFiles.pendingImage(in: dir) == nil)
    }

    @Test func aPlaceholderMeansTheImageIsOnlineAndPending() throws {
        let dir = try folder(); defer { try? FileManager.default.removeItem(at: dir) }
        let image = dir.appendingPathComponent("romfs.img")
        try Data([1]).write(to: CloudFiles.placeholder(of: image))
        #expect(CloudFiles.status(of: image) == .notDownloaded)
        #expect(CloudFiles.pendingImage(in: dir) == image)
    }
}
