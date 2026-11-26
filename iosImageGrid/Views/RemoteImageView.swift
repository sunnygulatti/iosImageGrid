//
//  RemoteImageView.swift
//  iosImageGrid
//
//  Created by Sunny on 26/11/26.
//

import SwiftUI
import UIKit

struct RemoteImageView: View {
    let url: URL
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var didFail = false

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color(.secondarySystemBackground))

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            } else if didFail {
                Image(systemName: "photo")
                    .font(.title3)
                    .foregroundStyle(.tertiary)
            } else {
                ProgressView()
                    .controlSize(.small)
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func loadImage() async {
        didFail = false
        do {
            let loaded = try await ImageCache.shared.image(for: url)
            if !Task.isCancelled {
                withAnimation(.easeIn(duration: 0.2)) {
                    image = loaded
                }
            }
        } catch {
            if !Task.isCancelled {
                didFail = true
            }
        }
    }
}
