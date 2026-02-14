//
//  WeatherViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/28.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
enum DayStatus: String {
    case completed
    case skippedWeather
    case missed
}
class WeatherViewModel: ObservableObject {
    //    Update streak
    
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var todayStatus: DayStatus?
    
    private let db = Firestore.firestore()
    
    var uid: String {
        Auth.auth().currentUser!.uid
    }
    //    End Update Streak
    //    Weather
    @Published var temperature: String = "--"
    @Published var windSpeed: String = "--"
    private let weatherService = WeatherService()
    let japanesePrefectures: [JapanesePrefecture] = [
        // Hokkaido Region
        JapanesePrefecture(code: 1, englishName: "Hokkaido", romajiName: "Hokkaido", kanjiName: "北海道"),
        
        // Tohoku Region
        JapanesePrefecture(code: 2, englishName: "Aomori", romajiName: "Aomori", kanjiName: "青森県"),
        JapanesePrefecture(code: 3, englishName: "Iwate", romajiName: "Iwate", kanjiName: "岩手県"),
        JapanesePrefecture(code: 4, englishName: "Miyagi", romajiName: "Miyagi", kanjiName: "宮城県"),
        JapanesePrefecture(code: 5, englishName: "Akita", romajiName: "Akita", kanjiName: "秋田県"),
        JapanesePrefecture(code: 6, englishName: "Yamagata", romajiName: "Yamagata", kanjiName: "山形県"),
        JapanesePrefecture(code: 7, englishName: "Fukushima", romajiName: "Fukushima", kanjiName: "福島県"),
        
        // Kanto Region
        JapanesePrefecture(code: 8, englishName: "Ibaraki", romajiName: "Ibaraki", kanjiName: "茨城県"),
        JapanesePrefecture(code: 9, englishName: "Tochigi", romajiName: "Tochigi", kanjiName: "栃木県"),
        JapanesePrefecture(code: 10, englishName: "Gunma", romajiName: "Gunma", kanjiName: "群馬県"),
        JapanesePrefecture(code: 11, englishName: "Saitama", romajiName: "Saitama", kanjiName: "埼玉県"),
        JapanesePrefecture(code: 12, englishName: "Chiba", romajiName: "Chiba", kanjiName: "千葉県"),
        JapanesePrefecture(code: 13, englishName: "Tokyo", romajiName: "Tokyo", kanjiName: "東京都"),
        JapanesePrefecture(code: 14, englishName: "Kanagawa", romajiName: "Kanagawa", kanjiName: "神奈川県"),
        
        // Chubu Region
        JapanesePrefecture(code: 15, englishName: "Niigata", romajiName: "Niigata", kanjiName: "新潟県"),
        JapanesePrefecture(code: 16, englishName: "Toyama", romajiName: "Toyama", kanjiName: "富山県"),
        JapanesePrefecture(code: 17, englishName: "Ishikawa", romajiName: "Ishikawa", kanjiName: "石川県"),
        JapanesePrefecture(code: 18, englishName: "Fukui", romajiName: "Fukui", kanjiName: "福井県"),
        JapanesePrefecture(code: 19, englishName: "Yamanashi", romajiName: "Yamanashi", kanjiName: "山梨県"),
        JapanesePrefecture(code: 20, englishName: "Nagano", romajiName: "Nagano", kanjiName: "長野県"),
        JapanesePrefecture(code: 21, englishName: "Gifu", romajiName: "Gifu", kanjiName: "岐阜県"),
        JapanesePrefecture(code: 22, englishName: "Shizuoka", romajiName: "Shizuoka", kanjiName: "静岡県"),
        JapanesePrefecture(code: 23, englishName: "Aichi", romajiName: "Aichi", kanjiName: "愛知県"),
        
        // Kansai/Kinki Region
        JapanesePrefecture(code: 24, englishName: "Mie", romajiName: "Mie", kanjiName: "三重県"),
        JapanesePrefecture(code: 25, englishName: "Shiga", romajiName: "Shiga", kanjiName: "滋賀県"),
        JapanesePrefecture(code: 26, englishName: "Kyoto", romajiName: "Kyoto", kanjiName: "京都府"),
        JapanesePrefecture(code: 27, englishName: "Osaka", romajiName: "Osaka", kanjiName: "大阪府"),
        JapanesePrefecture(code: 28, englishName: "Hyogo", romajiName: "Hyogo", kanjiName: "兵庫県"),
        JapanesePrefecture(code: 29, englishName: "Nara", romajiName: "Nara", kanjiName: "奈良県"),
        JapanesePrefecture(code: 30, englishName: "Wakayama", romajiName: "Wakayama", kanjiName: "和歌山県"),
        
        // Chugoku Region
        JapanesePrefecture(code: 31, englishName: "Tottori", romajiName: "Tottori", kanjiName: "鳥取県"),
        JapanesePrefecture(code: 32, englishName: "Shimane", romajiName: "Shimane", kanjiName: "島根県"),
        JapanesePrefecture(code: 33, englishName: "Okayama", romajiName: "Okayama", kanjiName: "岡山県"),
        JapanesePrefecture(code: 34, englishName: "Hiroshima", romajiName: "Hiroshima", kanjiName: "広島県"),
        JapanesePrefecture(code: 35, englishName: "Yamaguchi", romajiName: "Yamaguchi", kanjiName: "山口県"),
        
        // Shikoku Region
        JapanesePrefecture(code: 36, englishName: "Tokushima", romajiName: "Tokushima", kanjiName: "徳島県"),
        JapanesePrefecture(code: 37, englishName: "Kagawa", romajiName: "Kagawa", kanjiName: "香川県"),
        JapanesePrefecture(code: 38, englishName: "Ehime", romajiName: "Ehime", kanjiName: "愛媛県"),
        JapanesePrefecture(code: 39, englishName: "Kochi", romajiName: "Kochi", kanjiName: "高知県"),
        
        // Kyushu and Okinawa Region
        JapanesePrefecture(code: 40, englishName: "Fukuoka", romajiName: "Fukuoka", kanjiName: "福岡県"),
        JapanesePrefecture(code: 41, englishName: "Saga", romajiName: "Saga", kanjiName: "佐賀県"),
        JapanesePrefecture(code: 42, englishName: "Nagasaki", romajiName: "Nagasaki", kanjiName: "長崎県"),
        JapanesePrefecture(code: 43, englishName: "Kumamoto", romajiName: "Kumamoto", kanjiName: "熊本県"),
        JapanesePrefecture(code: 44, englishName: "Oita", romajiName: "Oita", kanjiName: "大分県"),
        JapanesePrefecture(code: 45, englishName: "Miyazaki", romajiName: "Miyazaki", kanjiName: "宮崎県"),
        JapanesePrefecture(code: 46, englishName: "Kagoshima", romajiName: "Kagoshima", kanjiName: "鹿児島県"),
        JapanesePrefecture(code: 47, englishName: "Okinawa", romajiName: "Okinawa", kanjiName: "沖縄県")
    ]
    // MARK: - Update streak logic
    func updateStreak(status: DayStatus, weather: String?) {
        
        let today = todayString()
        
        switch status {
        case .completed:
            currentStreak += 1
            longestStreak = max(longestStreak, currentStreak)
            
        case .skippedWeather:
            // giữ nguyên streak
            break
            
        case .missed:
            currentStreak = 0
        }
        
        todayStatus = status
        
        saveDailyActivity(
            date: today,
            status: status,
            weather: weather
        )
        
        saveUserStreak()
    }
    
    // MARK: - Firestore
    private func saveDailyActivity(date: String,
                                   status: DayStatus,
                                   weather: String?) {
        
        db.collection("users")
            .document(uid)
            .collection("dailyActivities")
            .document(date)
            .setData([
                "date": date,
                "status": status.rawValue,
                "weather": weather ?? "",
                "createdAt": Timestamp()
            ])
    }
    
    private func saveUserStreak() {
        db.collection("users")
            .document(uid)
            .updateData([
                "currentStreak": currentStreak,
                "longestStreak": longestStreak,
                "lastActiveDate": todayString()
            ])
    }
    
    private func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
    func updateCheckWeatherToday()async throws{
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ Chưa đăng nhập")
            return
        }
        
        let db = Firestore.firestore()
        
        try await db.collection("users")
            .document(userId)
            .updateData([
                "checkWeatherToday": true
            ])
        
    }
    func checkWeatherAndNotify() async {
        guard let userId = Auth.auth().currentUser?.uid else {return}
        let db = Firestore.firestore()
       
        
        do{
            let snapshot = try await db.collection("users").document(userId).getDocument()
                  guard let data = snapshot.data() else {
                      print("❌ Không tìm thấy user data")
                      return
                  }
            let checkWeather = data["checkWeatherToday"] as? Bool ?? false
            let area = data["area"] as? String ?? "東京都"
            var romaji = ""
            if let prefecture = japanesePrefectures.first(where: { $0.kanjiName == area }) {
                 romaji = prefecture.romajiName
               
            } else {
                // Trường hợp không tìm thấy (ví dụ Firestore lưu "Tokyo" thay vì "東京都")
                print("見つからない: \(area)")
            }
            print("Checking Romaji \(romaji)")
            WeatherService().fetchWeather(city:  romaji) { isBad, weather in
                print("\(isBad) and \(weather) and \(checkWeather)")
//                if !checkWeather{
//                    NotificationService.shared.sendWeatherNotification(weather: weather)
//                    Task{
//                        try await self.updateCheckWeatherToday()
//                    }
//                }
               
                if isBad && !checkWeather  {
                    NotificationService.shared.sendWeatherNotification(weather: weather)
                }else{
                    Task{
                        do {
                            try await self.updateCheckWeatherToday()
                        } catch {
                            print("❌ Update checkWeatherToday lỗi: \(error)")
                        }
                    }
                    
                }
            }
        }catch{
            print("❌ Lỗi khi lấy user: \(error)")
        }
        //        NotificationService.shared.sendWeatherNotification(weather: "Rain")
      
    }
    
    
}
