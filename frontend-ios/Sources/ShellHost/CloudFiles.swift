import Foundation

/// Whether a file of iCloud Drive is on this device.
public enum CloudFileStatus: Equatable, Sendable {
    case local
    case notDownloaded
    case downloading
}

/// iCloud Drive can keep a file online only. The system then lists it as `.<name>.icloud` (older layout) or as the file itself, flagged
/// "not downloaded". A game reads `romfs.img` as a plain local file, so Play has to wait until the whole image is on the device.
public enum CloudFiles {
    public static func placeholder(of url: URL) -> URL {
        url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).icloud")
    }

    /// `.local` also covers a file that is not in iCloud Drive at all, and a file that does not exist.
    public static func status(of url: URL, fileManager fm: FileManager = .default) -> CloudFileStatus {
        guard fm.fileExists(atPath: url.path) else {
            return fm.fileExists(atPath: placeholder(of: url).path) ? .notDownloaded : .local
        }
        let keys: Set<URLResourceKey> = [.isUbiquitousItemKey, .ubiquitousItemDownloadingStatusKey, .ubiquitousItemIsDownloadingKey]
        guard let values = try? url.resourceValues(forKeys: keys), values.isUbiquitousItem == true else { return .local }
        if values.ubiquitousItemIsDownloading == true { return .downloading }
        return values.ubiquitousItemDownloadingStatus == .notDownloaded ? .notDownloaded : .local
    }

    /// Asks the system to bring the file in. It returns at once, the download runs in the background.
    public static func startDownload(of url: URL, fileManager fm: FileManager = .default) {
        try? fm.startDownloadingUbiquitousItem(at: url)
    }

    /// The `romfs.img` of `folder` when it is waiting in iCloud Drive (the file or its placeholder), else nil.
    public static func pendingImage(in folder: URL, fileManager fm: FileManager = .default) -> URL? {
        let image = folder.appendingPathComponent("romfs.img")
        return status(of: image, fileManager: fm) == .local ? nil : image
    }
}
