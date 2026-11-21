//
//  ImageCache.swift
//  iosImageGrid
//
//  Created by Sunny on 21/11/26.
//

import CryptoKit
import Foundation
import UIKit

actor ImageCache {
    static let shared = ImageCache()

    private let memoryCache = NSCache<NSString, UIImage>()
    private let fileManager: FileManager
    private let diskDirectory: URL
    private var inFlightTasks: [URL: Task<UIImage, Error>] = [:]

    init(
        fileManager: FileManager = .default,
        directoryName: String = "iosImageGridCache"
    ) {
        self.fileManager = fileManager
        let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        self.diskDirectory = cachesURL.appendingPathComponent(directoryName, isDirectory: true)

        memoryCache.countLimit = 200
        memoryCache.totalCostLimit = 60 * 1024 * 1024 // 60 MB

        try? fileManager.createDirectory(at: diskDirectory, withIntermediateDirectories: true)
    }

    func image(for url: URL) async throws -> UIImage {
        let key = cacheKey(for: url)

        if let cached = memoryCache.object(forKey: key as NSString) {
            return cached
        }

        if let diskImage = loadFromDisk(key: key) {
            memoryCache.setObject(diskImage, forKey: key as NSString, cost: imageCost(diskImage))
            return diskImage
        }

        if let existingTask = inFlightTasks[url] {
            return try await existingTask.value
        }

        let task = Task<UIImage, Error> {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                throw URLError(.badServerResponse)
            }

            guard let image = UIImage(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }

            return image
        }

        inFlightTasks[url] = task

        do {
            let image = try await task.value
            inFlightTasks[url] = nil
            store(image, forKey: key)
            return image
        } catch {
            inFlightTasks[url] = nil
            throw error
        }
    }

    func store(_ image: UIImage, forKey key: String) {
        memoryCache.setObject(image, forKey: key as NSString, cost: imageCost(image))
        saveToDisk(image, key: key)
    }

    func clear() {
        memoryCache.removeAllObjects()
        try? fileManager.removeItem(at: diskDirectory)
        try? fileManager.createDirectory(at: diskDirectory, withIntermediateDirectories: true)
    }

    // MARK: - Helpers

    func cacheKey(for url: URL) -> String {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func loadFromDisk(key: String) -> UIImage? {
        let fileURL = diskDirectory.appendingPathComponent(key)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    private func saveToDisk(_ image: UIImage, key: String) {
        guard let data = image.jpegData(compressionQuality: 0.85) else { return }
        let fileURL = diskDirectory.appendingPathComponent(key)
        try? data.write(to: fileURL, options: .atomic)
    }

    private func imageCost(_ image: UIImage) -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        return cgImage.bytesPerRow * cgImage.height
    }
}
