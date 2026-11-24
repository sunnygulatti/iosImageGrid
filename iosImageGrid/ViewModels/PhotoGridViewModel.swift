//
//  PhotoGridViewModel.swift
//  iosImageGrid
//
//  Created by Sunny on 24/11/26.
//

import Foundation
import Observation

enum GridLayout: Int, CaseIterable {
    case two = 2
    case three = 3
    case four = 4

    var next: GridLayout {
        switch self {
        case .two: return .three
        case .three: return .four
        case .four: return .two
        }
    }

    var systemImage: String {
        switch self {
        case .two: return "square.grid.2x2"
        case .three: return "square.grid.3x3"
        case .four: return "square.grid.4x3.fill"
        }
    }
}

@MainActor
@Observable
final class PhotoGridViewModel {
    private(set) var photos: [GridPhoto] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    var layout: GridLayout = .three

    private let service: PhotoServiceProtocol
    private var currentPage = 1
    private var canLoadMore = true
    private let pageSize = 30

    init(service: PhotoServiceProtocol = PhotoService()) {
        self.service = service
    }

    func loadInitialIfNeeded() async {
        guard photos.isEmpty, !isLoading else { return }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil
        currentPage = 1
        canLoadMore = true

        do {
            let fetched = try await service.fetchPhotos(page: 1, limit: pageSize)
            photos = fetched
            canLoadMore = fetched.count >= pageSize
        } catch {
            if photos.isEmpty {
                errorMessage = error.localizedDescription
            }
        }

        isLoading = false
    }

    func loadMoreIfNeeded(currentItem item: GridPhoto) async {
        guard canLoadMore, !isLoading, !isLoadingMore else { return }
        guard let index = photos.firstIndex(where: { $0.id == item.id }),
              index >= photos.count - 6 else {
            return
        }

        isLoadingMore = true
        let nextPage = currentPage + 1

        do {
            let fetched = try await service.fetchPhotos(page: nextPage, limit: pageSize)
            let existingIDs = Set(photos.map(\.id))
            let uniqueNew = fetched.filter { !existingIDs.contains($0.id) }
            photos.append(contentsOf: uniqueNew)
            currentPage = nextPage
            canLoadMore = fetched.count >= pageSize
        } catch {
            // Keep existing items on pagination failure; user can scroll or refresh.
        }

        isLoadingMore = false
    }

    func cycleLayout() {
        layout = layout.next
    }
}
