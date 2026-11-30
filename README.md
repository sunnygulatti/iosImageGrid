# iosImageGrid

A lightweight SwiftUI photo grid app for iOS with memory/disk image caching, adaptive column layouts, infinite scroll pagination, and a zoomable detail viewer.

## Screenshots & Demo

| Grid View | Scrolled Feed |
| :---: | :---: |
| <img src="assets/grid-home.png" width="260" alt="Photo Grid Home" /> | <img src="assets/grid-scrolled.png" width="260" alt="Photo Grid Scrolled" /> |

- **Screen Recording**: [Watch App Demo (MP4)](assets/demo.mp4)

## Features

- **Adaptive Grid**: Switch between 2, 3, and 4 columns from the navigation bar.
- **Two-Tier Image Cache**: Actor-isolated `NSCache` memory cache backed by a SHA-256 keyed disk cache in `Caches`, with request deduplication for in-flight downloads.
- **Pagination & Refresh**: Pull-to-refresh and automatic next-page loading as you scroll.
- **Photo Detail View**: Full-screen preview with pinch-to-zoom, double-tap zoom, image dimensions, and native `ShareLink`.
- **Clean Error Handling**: Empty/error states using `ContentUnavailableView` with retry support.

## Architecture

```
iosImageGrid/
├── App/
│   └── iosImageGridApp.swift       # App entry point
├── Models/
│   └── GridPhoto.swift             # Codable photo model & thumbnail URL helper
├── Services/
│   ├── PhotoService.swift          # Async/await URLSession client
│   └── ImageCache.swift            # Thread-safe actor for memory + disk caching
├── ViewModels/
│   └── PhotoGridViewModel.swift    # @Observable state & pagination logic
└── Views/
    ├── PhotoGridView.swift         # Main LazyVGrid & toolbar controls
    ├── RemoteImageView.swift       # Reusable cached async image view
    └── PhotoDetailView.swift       # Zoomable detail modal
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 6.0

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/sunnygulatti/iosImageGrid.git
   ```
2. Open `iosImageGrid.xcodeproj` in Xcode.
3. Select an iOS Simulator (e.g., iPhone 17) and press **Cmd + R** to run, or **Cmd + U** to run the unit tests.
