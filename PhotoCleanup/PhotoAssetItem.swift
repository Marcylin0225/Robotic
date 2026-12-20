import Photos
import SwiftUI

struct PhotoAssetItem: Identifiable {
    let asset: PHAsset
    var id: String { asset.localIdentifier }

    var isVideo: Bool { asset.mediaType == .video }
    var capturedAt: Date { asset.creationDate ?? .distantPast }
}
