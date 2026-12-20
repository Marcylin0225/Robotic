import Photos
import SwiftUI

struct ContentView: View {
    @StateObject private var library = PhotoLibraryManager()
    @StateObject private var reminders = DailyReminderManager()
    @State private var selectedIDs = Set<String>()
    @State private var showDeleteConfirmation = false

    private var selectedAssets: [PhotoAssetItem] {
        library.assets.filter { selectedIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                reminderCard

                Group {
                    if library.isLoading {
                        ProgressView("正在讀取今天的照片與影片…")
                    } else if library.authorizationStatus != .authorized && library.authorizationStatus != .limited {
                        permissionView
                    } else if library.assets.isEmpty {
                        ContentUnavailableView(
                            "今天沒有照片或影片",
                            systemImage: "photo",
                            description: Text("拍攝新照片後，回來重新整理即可。")
                        )
                    } else {
                        mediaGrid
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.top, 12)
            .navigationTitle("今日相簿清理")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(selectedIDs.count == library.assets.count ? "取消全選" : "全選") {
                        if selectedIDs.count == library.assets.count {
                            selectedIDs.removeAll()
                        } else {
                            selectedIDs = Set(library.assets.map(\.id))
                        }
                    }
                    .disabled(library.assets.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await library.requestAccessAndLoadToday() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !selectedIDs.isEmpty {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("刪除已選取的 \(selectedIDs.count) 個項目", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
            }
            .alert("確定要刪除嗎？", isPresented: $showDeleteConfirmation) {
                Button("取消", role: .cancel) {}
                Button("刪除 \(selectedIDs.count) 個項目", role: .destructive) {
                    let items = selectedAssets
                    selectedIDs.removeAll()
                    Task { await library.delete(items) }
                }
            } message: {
                Text("這些照片與影片會從圖庫刪除，並通常移至「最近刪除」。此操作請確認後再進行。")
            }
            .alert("提示", isPresented: Binding(
                get: { library.errorMessage != nil },
                set: { if !$0 { library.errorMessage = nil } }
            )) {
                Button("好", role: .cancel) { library.errorMessage = nil }
            } message: {
                Text(library.errorMessage ?? "")
            }
            .task {
                await library.requestAccessAndLoadToday()
            }
        }
    }

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "bell.badge")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .frame(width: 42, height: 42)
                    .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text("每日清理提醒").font(.headline)
                    Text(reminders.isEnabled ? "提醒已啟用" : "設定每天提醒自己的時間")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if reminders.isEnabled {
                    Button("關閉提醒", role: .destructive) {
                        reminders.disableDailyReminder()
                    }
                    .font(.caption.weight(.semibold))
                }
            }
            Divider()
            HStack {
                Label("提醒時間", systemImage: "clock").font(.subheadline)
                Spacer()
                DatePicker("提醒時間", selection: $reminders.reminderTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
            Button {
                Task { await reminders.saveDailyReminder() }
            } label: {
                Label(reminders.isEnabled ? "更新提醒時間" : "儲存並開啟每日提醒", systemImage: "bell")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            if let message = reminders.message {
                Text(message).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var permissionView: some View {
        ContentUnavailableView {
            Label("需要照片圖庫權限", systemImage: "photo.badge.exclamationmark")
        } description: {
            Text("請允許 App 存取照片，才能列出今天拍攝的照片與影片。")
        } actions: {
            Button("重新請求權限") {
                Task { await library.requestAccessAndLoadToday() }
            }
        }
    }

    private var mediaGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 3) {
                ForEach(library.assets) { item in
                    Button {
                        if selectedIDs.contains(item.id) {
                            selectedIDs.remove(item.id)
                        } else {
                            selectedIDs.insert(item.id)
                        }
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            AssetThumbnail(item: item, manager: library)
                                .aspectRatio(1, contentMode: .fill)
                                .frame(maxWidth: .infinity)
                                .clipped()
                            if item.isVideo {
                                Image(systemName: "video.fill")
                                    .font(.caption)
                                    .padding(5)
                                    .foregroundStyle(.white)
                                    .background(.black.opacity(0.6), in: Capsule())
                                    .padding(5)
                            }
                            if selectedIDs.contains(item.id) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white, .blue)
                                    .padding(6)
                            }
                        }
                        .overlay {
                            if selectedIDs.contains(item.id) {
                                Color.blue.opacity(0.2)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 3)
            Text("共 \(library.assets.count) 個今日項目")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding()
        }
    }
}

private struct AssetThumbnail: View {
    let item: PhotoAssetItem
    @ObservedObject var manager: PhotoLibraryManager
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay { ProgressView() }
                }
            }
            .onAppear {
                manager.thumbnail(for: item.asset, size: CGSize(width: geometry.size.width * 2, height: geometry.size.height * 2)) {
                    image = $0
                }
            }
        }
    }
}
