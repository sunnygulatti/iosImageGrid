//
//  PhotoGridView.swift
//  iosImageGrid
//
//  Created by Sunny on 26/11/26.
//

import SwiftUI

struct PhotoGridView: View {
    @State private var viewModel = PhotoGridViewModel()
    @State private var selectedPhoto: GridPhoto?

    private let spacing: CGFloat = 2

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: spacing),
            count: viewModel.layout.rawValue
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.photos.isEmpty {
                    ProgressView("Loading photos…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let errorMessage = viewModel.errorMessage, viewModel.photos.isEmpty {
                    ContentUnavailableView {
                        Label("Unable to Load Photos", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Try Again") {
                            Task { await viewModel.refresh() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    gridScrollView
                }
            }
            .navigationTitle("Photos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.snappy(duration: 0.25)) {
                            viewModel.cycleLayout()
                        }
                    } label: {
                        Image(systemName: viewModel.layout.systemImage)
                    }
                    .accessibilityLabel("Change grid columns")
                }
            }
            .sheet(item: $selectedPhoto) { photo in
                PhotoDetailView(photo: photo)
            }
        }
        .task {
            await viewModel.loadInitialIfNeeded()
        }
    }

    private var gridScrollView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(viewModel.photos) { photo in
                    Button {
                        selectedPhoto = photo
                    } label: {
                        RemoteImageView(url: photo.thumbnailURL())
                            .aspectRatio(1, contentMode: .fill)
                            .clipped()
                    }
                    .buttonStyle(.plain)
                    .task {
                        await viewModel.loadMoreIfNeeded(currentItem: photo)
                    }
                }
            }
            .padding(.horizontal, spacing)

            if viewModel.isLoadingMore {
                ProgressView()
                    .padding(.vertical, 20)
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}

#Preview {
    PhotoGridView()
}
