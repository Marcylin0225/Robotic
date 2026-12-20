import Foundation
import UserNotifications

@MainActor
final class DailyReminderManager: ObservableObject {
    @Published private(set) var isEnabled = UserDefaults.standard.bool(forKey: Self.enabledKey)
    @Published var message: String?

    private static let enabledKey = "dailyPhotoCleanupReminderEnabled"
    private let notificationID = "daily-photo-cleanup-reminder"

    func enableDailyReminder() async {
        message = nil

        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])

            guard granted else {
                message = "尚未取得通知權限。請到 iPhone 設定中允許此 App 傳送通知。"
                return
            }

            var dateComponents = DateComponents()
            dateComponents.hour = 22
            dateComponents.minute = 0

            let content = UNMutableNotificationContent()
            content.title = "今日相簿整理時間"
            content.body = "花一點時間看看今天拍攝的照片與影片吧！"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: notificationID,
                content: content,
                trigger: trigger
            )

            try await center.add(request)
            isEnabled = true
            UserDefaults.standard.set(true, forKey: Self.enabledKey)
            message = nil
        } catch {
            message = "提醒設定失敗：\\(error.localizedDescription)"
        }
    }

    func disableDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [notificationID]
        )
        isEnabled = false
        UserDefaults.standard.set(false, forKey: Self.enabledKey)
        message = nil
    }
}
