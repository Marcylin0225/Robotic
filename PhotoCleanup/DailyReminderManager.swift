import Foundation
import UserNotifications

@MainActor
final class DailyReminderManager: ObservableObject {
    @Published private(set) var isEnabled = UserDefaults.standard.bool(forKey: Self.enabledKey)
    @Published var message: String?

    @Published var reminderTime: Date = {
        let defaults = UserDefaults.standard
        let hour = defaults.object(forKey: Self.hourKey) as? Int ?? 22
        let minute = defaults.object(forKey: Self.minuteKey) as? Int ?? 0
        return Calendar.current.date(from: DateComponents(year: 2001, month: 1, day: 1, hour: hour, minute: minute)) ?? Date()
    }() {
        didSet {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
            UserDefaults.standard.set(parts.hour ?? 22, forKey: Self.hourKey)
            UserDefaults.standard.set(parts.minute ?? 0, forKey: Self.minuteKey)
        }
    }

    private static let enabledKey = "dailyPhotoCleanupReminderEnabled"
    private static let hourKey = "dailyPhotoCleanupReminderHour"
    private static let minuteKey = "dailyPhotoCleanupReminderMinute"
    private let notificationID = "daily-photo-cleanup-reminder"

    func saveDailyReminder() async {
        message = nil
        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            guard granted else {
                message = "通知權限未開啟。請到 iPhone 設定中允許此 App 傳送通知。"
                return
            }
            let parts = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
            var time = DateComponents()
            time.hour = parts.hour
            time.minute = parts.minute

            let content = UNMutableNotificationContent()
            content.title = "今日相簿整理時間"
            content.body = "花一點時間看看今天拍攝的照片與影片吧！"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
            try await center.add(request)
            isEnabled = true
            UserDefaults.standard.set(true, forKey: Self.enabledKey)
            message = "已設定每天提醒。"
        } catch {
            message = "提醒設定失敗：\(error.localizedDescription)"
        }
    }

    func disableDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
        isEnabled = false
        UserDefaults.standard.set(false, forKey: Self.enabledKey)
        message = "每日提醒已關閉。"
    }
}
