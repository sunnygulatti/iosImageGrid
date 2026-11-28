//
//  PhotoGridViewModelTests.swift
//  iosImageGridTests
//
//  Created by Sunny on 28/11/26.
//

import XCTest
@testable import iosImageGrid

@MainActor
final class PhotoGridViewModelTests: XCTestCase {
    func testRefreshLoadsFirstPage() async {
        let mockService = MockPhotoService()
        mockService.pages[1] = Self.makePhotos(count: 30, startID: 0)

        let viewModel = PhotoGridViewModel(service: mockService)
        await viewModel.refresh()

        XCTAssertEqual(viewModel.photos.count, 30)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testRefreshSetsErrorWhenEmptyAndRequestFails() async {
        let mockService = MockPhotoService()
        mockService.shouldThrow = true

        let viewModel = PhotoGridViewModel(service: mockService)
        await viewModel.refresh()

        XCTAssertTrue(viewModel.photos.isEmpty)
        XCTAssertNotNil(viewModel.errorMessage)
    }

    func testLoadMoreAppendsNextPageNearEnd() async {
        let mockService = MockPhotoService()
        let firstPage = Self.makePhotos(count: 30, startID: 0)
        let secondPage = Self.makePhotos(count: 15, startID: 30)
        mockService.pages[1] = firstPage
        mockService.pages[2] = secondPage

        let viewModel = PhotoGridViewModel(service: mockService)
        await viewModel.refresh()

        let triggerItem = viewModel.photos[26]
        await viewModel.loadMoreIfNeeded(currentItem: triggerItem)

        XCTAssertEqual(viewModel.photos.count, 45)
    }

    func testCycleLayoutRotatesThroughOptions() {
        let viewModel = PhotoGridViewModel(service: MockPhotoService())

        XCTAssertEqual(viewModel.layout, .three)
        viewModel.cycleLayout()
        XCTAssertEqual(viewModel.layout, .four)
        viewModel.cycleLayout()
        XCTAssertEqual(viewModel.layout, .two)
        viewModel.cycleLayout()
        XCTAssertEqual(viewModel.layout, .three)
    }

    private static func makePhotos(count: Int, startID: Int) -> [GridPhoto] {
        (0..<count).map { offset in
            let id = "\(startID + offset)"
            return GridPhoto(
                id: id,
                author: "Author \(id)",
                width: 1200,
                height: 900,
                url: URL(string: "https://example.com/\(id)")!,
                downloadURL: URL(string: "https://picsum.photos/id/\(id)/1200/900")!
            )
        }
    }
}

private final class MockPhotoService: PhotoServiceProtocol, @unchecked Sendable {
    var pages: [Int: [GridPhoto]] = [:]
    var shouldThrow = false

    func fetchPhotos(page: Int, limit: Int) async throws -> [GridPhoto] {
        if shouldThrow {
            throw PhotoServiceError.invalidResponse(statusCode: 500)
        }
        return pages[page] ?? []
    }
}
