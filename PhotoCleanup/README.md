# 今日相簿清理 iPhone App

A native SwiftUI starter app that lists photos and videos captured today, lets you select items, and deletes them only after an in-app confirmation.

## Requirements
- macOS with Xcode 15 or later
- iOS 17 or later
- iPhone Photos permission
- iPhone notification permission (optional, for daily reminders)

## Add to Xcode
1. Open Xcode and choose **File → New → Project → iOS → App**.
2. Set Product Name to `PhotoCleanup`, Interface to **SwiftUI**, Language to **Swift**.
3. Add the five Swift files in this folder to the app target:
   - `PhotoCleanupApp.swift`
   - `ContentView.swift`
   - `PhotoLibraryManager.swift`
   - `PhotoAssetItem.swift`
   - `DailyReminderManager.swift`
4. In the app target's **Info** settings, add:
   - **Privacy - Photo Library Usage Description** (`NSPhotoLibraryUsageDescription`): “此 App 會讀取今天拍攝的照片與影片，供你選取及清理。”
   - **Privacy - Photo Library Additions Usage Description** (`NSPhotoLibraryAddUsageDescription`) is not needed because the app does not save media.
5. Set the deployment target to iOS 17 or later, then run on your iPhone.

## Features
- Queries assets whose creation date falls within today's local calendar day
- Displays image thumbnails and video markers
- Select individual assets or select all
- Shows the number of selected items
- Requires confirmation before deleting
- Refreshes the list after a successful deletion
- Lets users choose a daily reminder time in the app and schedule a repeating local notification
- Requests notification permission when the user saves/enables the reminder
- Saves the selected time on the device and lets the user update or turn off the reminder

## Privacy and behavior
- Media remains in the iPhone Photos library; this app does not upload it.
- Access is requested from the user. Limited Photos access only shows assets Apple makes available to the app.
- Deletion is an explicit user action. iOS may move deleted items to Recently Deleted.
- Notifications are scheduled locally on the iPhone; no server or account is required.
- Tapping the reminder notification opens the app. The app does not automatically delete photos.
- This starter project contains Swift source files, not a generated Xcode project file. Create the Xcode app shell using the steps above and add these files to its target.
