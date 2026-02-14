

import Foundation
import UserNotifications
enum WeatherJP {
    static func title(from main: String) -> String {
        switch main.lowercased() {
        case "clear":
            return "晴れ"
        case "clouds":
            return "曇り"
        case "rain":
            return "雨"
        case "drizzle":
            return "小雨"
        case "thunderstorm":
            return "雷雨"
        case "snow":
            return "雪"
        case "mist", "fog", "haze":
            return "霧"
        default:
            return "天候不明"
        }
    }
}
class NotificationService {

    static let shared = NotificationService()

    private init() {
        setupActions()
    }

    private func setupActions() {

        let runAction = UNNotificationAction(
            identifier: "RUN_ACTION",
            title: "走る",
            options: [.foreground]
        )

        let skipAction = UNNotificationAction(
            identifier: "SKIP_ACTION",
            title: "今日は休む",
            options: []
        )

        let category = UNNotificationCategory(
            identifier: "WEATHER_CATEGORY",
            actions: [runAction, skipAction],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current()
            .setNotificationCategories([category])
    }

    func sendWeatherNotification(weather: String) {
        let weatherJP = WeatherJP.title(from:weather )
        let content = UNMutableNotificationContent()
        content.title = "🌧 悪天候通知"
        content.body = "今日は\(weatherJP)です。走りますか？"
        content.categoryIdentifier = "WEATHER_CATEGORY"
        content.userInfo = ["navigate": "streak"]

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 1,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        print("✅ SEND NOTIFICATION:", content)
        UNUserNotificationCenter.current().add(request)
    }
}

