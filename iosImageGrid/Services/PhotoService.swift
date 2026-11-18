//
//  PhotoService.swift
//  iosImageGrid
//
//  Created by Sunny on 18/11/26.
//

import Foundation

enum PhotoServiceError: LocalizedError {
    case invalidURL
    case invalidResponse(statusCode: Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Unable to construct the request URL."
        case .invalidResponse(let statusCode):
            return "Server returned an unexpected response (\(statusCode))."
        case .decodingFailed:
            return "Unable to parse the photo feed."
        }
    }
}

protocol PhotoServiceProtocol: Sendable {
    func fetchPhotos(page: Int, limit: Int) async throws -> [GridPhoto]
}

final class PhotoService: PhotoServiceProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchPhotos(page: Int, limit: Int = 30) async throws -> [GridPhoto] {
        var components = URLComponents(string: "https://picsum.photos/v2/list")
        components?.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit))
        ]

        guard let url = components?.url else {
            throw PhotoServiceError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw PhotoServiceError.invalidResponse(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode([GridPhoto].self, from: data)
        } catch {
            throw PhotoServiceError.decodingFailed
        }
    }
}
