//
//  GridPhoto.swift
//  iosImageGrid
//
//  Created by Sunny on 18/11/26.
//

import Foundation

struct GridPhoto: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let author: String
    let width: Int
    let height: Int
    let url: URL
    let downloadURL: URL

    enum CodingKeys: String, CodingKey {
        case id
        case author
        case width
        case height
        case url
        case downloadURL = "download_url"
    }

    /// Downsampled thumbnail URL for smooth grid scrolling.
    func thumbnailURL(size: Int = 400) -> URL {
        URL(string: "https://picsum.photos/id/\(id)/\(size)/\(size)") ?? downloadURL
    }

    var aspectRatio: CGFloat {
        guard height > 0 else { return 1.0 }
        return CGFloat(width) / CGFloat(height)
    }
}

extension GridPhoto {
    static let sample = GridPhoto(
        id: "10",
        author: "Paul Jarvis",
        width: 2500,
        height: 1667,
        url: URL(string: "https://unsplash.com/photos/6J--NXulQCs")!,
        downloadURL: URL(string: "https://picsum.photos/id/10/2500/1667")!
    )
}
