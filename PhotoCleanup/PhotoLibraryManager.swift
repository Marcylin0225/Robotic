import Photos
import SwiftUI

@MainActor
final class PhotoLibraryManager: ObservableObject {
    @Published private(set) var assets: [PhotoAssetItem] = []
    @Published var authorizationStatus: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let imageManager = PHCachingImageManager()

    func requestAccessAndLoadToday() async {
        isLoading = true
        errorMessage = nil

        var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .notDetermined {
            status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        }
        authorizationStatus = status

        guard status == .authorized || status == .limited else {
            assets = []
            errorMessage = "請在設定中允許此 App 存取照片圖庫。"
            isLoading = false
            return
        }

        loadTodayAssets()
        isLoading = false
    }

    func loadTodayAssets() {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return }

        let options = PHFetchOptions()
        options.predicate = NSPredicate(
            format: "creationDate >= %@ AND creationDate < %@",
            start as NSDate,
            end as NSDate
        )
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        let result = PHAsset.fetchAssets(with: options)
        var fetched: [PhotoAssetItem] = []
        result.enumerateObjects { asset, _, _ in
            fetched.append(PhotoAssetItem(asset: asset))
        }
        assets = fetched
    }

    func thumbnail(for asset: PHAsset, size: CGSize, completion: @escaping (UIImage?) -> Void) {
        let options = PHImageRequestOptions()
        options.deliveryMode = . opportunistic
        options.resizeMode = .fast
        options.isSynchronous = false
        imageManager.requestImage(
            for: asset,
            targetSize: size,
            contentMode: .aspectFill,
            options: options,
            resultHandler: { image, _ in completion(image) }
        )
    }

    func delete(_ selected: [PhotoAssetItem]) async {
        guard !selected.isEmpty else { return }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(selected.map(\.asset) as NSArray)
            }
            loadTodayAssets()
        } catch {
            errorMessage = "刪除失敗：\(error.localizedDescription)"
        }
    }
}
