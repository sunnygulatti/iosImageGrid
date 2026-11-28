//
//  ImageCacheTests.swift
//  iosImageGridTests
//
//  Created by Sunny on 28/11/26.
//

import UIKit
import XCTest
@testable import iosImageGrid

final class ImageCacheTests: XCTestCase {
    func testCacheKeyIsDeterministicAndUniquePerURL() async {
        let cache = ImageCache(directoryName: "iosImageGridTests-\(UUID().uuidString)")
        let urlA = URL(string: "https://picsum.photos/id/10/400/400")!
        let urlB = URL(string: "https://picsum.photos/id/11/400/400")!

        let keyA1 = await cache.cacheKey(for: urlA)
        let keyA2 = await cache.cacheKey(for: urlA)
        let keyB = await cache.cacheKey(for: urlB)

        XCTAssertEqual(keyA1, keyA2)
        XCTAssertNotEqual(keyA1, keyB)

        await cache.clear()
    }
}
