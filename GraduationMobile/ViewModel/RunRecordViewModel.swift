//
//  RunRecordViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/13.
//

import Foundation
import SwiftUI
import Firebase
import FirebaseAuth
struct RunRecord: Identifiable {
    let id = UUID()
    let date: Date
    let distanceKm: Double
    let steps: Int
    let durationSec: Int
}
struct StepCount: Identifiable {
    let id = UUID()
    let label: String // Thứ, Ngày hoặc Tháng
    let steps: Int
    let date:Date
}

extension RunRecord {
    static let mock: [RunRecord] = [
        RunRecord(date: Date(), distanceKm: 3.9, steps: 2396, durationSec: 1600),
        RunRecord(date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
                  distanceKm: 5.2, steps: 4100, durationSec: 2100),
        RunRecord(date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
                  distanceKm: 7.1, steps: 6200, durationSec: 3200),
    ]
}
struct UserData{
    let maxDisTance:Double
    let maxStreak:Int
    let individual: Int
    let community:Int
    let weekMaxStep:Int
}
struct HistoryStep: Identifiable {
    let id = UUID()
    let date: String   // "2026-01-25"
    let label: String
    let steps: Int
}
class RunRecordViewModel:ObservableObject{
    @Published var records: [RunRecord] = RunRecord.mock
    @Published var weeklyData: [StepCount] = []
    @Published var monthlyData: [StepCount] = []
    @Published var yearlySteps: [StepCount] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private let formatter: DateFormatter
    @Published var userData:UserData?
    //    For Calendar Page
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    @Published var historySteps : [HistoryStep] = []
    let years: [Int]
    let months = Array(1...12)
    init() {
        formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let currentYear = Calendar.current.component(.year, from: Date())
        self.years = Array((currentYear - 5)...currentYear)
        self.selectedYear = currentYear
        self.selectedMonth = Calendar.current.component(.month, from: Date())
    }
    // 最長距離
    var longestDistance: Double {
        records.map { $0.distanceKm }.max() ?? 0
    }
    private let formatterYear: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX") // 🔥 CỰC KỲ QUAN TRỌNG
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = "dd/MM/yyyy"
        return f
    }()
    func calculateStreak(
        lastWorkoutDate: Date?,
        currentTempStreak: Int,
        maxStreak: Int
    ) -> (temp: Int, max: Int) {
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        guard let lastDate = lastWorkoutDate else {
            return (1, max(maxStreak, 1))
        }
        
        let lastDay = calendar.startOfDay(for: lastDate)
        let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
        
        if diff == 0 {
            return (currentTempStreak, maxStreak)
        } else if diff == 1 {
            let newTemp = currentTempStreak + 1
            return (newTemp, max(maxStreak, newTemp))
        } else {
            return (1, max(maxStreak, 1))
        }
    }
    @MainActor
    func updateWorkoutResult() async throws {
        
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let ref = Firestore.firestore()
            .collection("users")
            .document(uid)
        
        let snapshot = try await ref.getDocument()
        guard let data = snapshot.data() else { return }
        
        let maxDistance = data["maxDistance"] as? Double ?? 0
        let maxStreak = data["maxStreak"] as? Int ?? 0
        let maxTempStreak = data["maxTempStreak"] as? Int ?? 0
        let lastWorkoutDate =
        (data["lastWorkoutDate"] as? Timestamp)?.dateValue()
        
        
        // ✅ streak
        let streak = calculateStreak(
            lastWorkoutDate: lastWorkoutDate,
            currentTempStreak: maxTempStreak,
            maxStreak: maxStreak
        )
        
        // ✅ update DB
        try await ref.updateData([
            "maxTempStreak": streak.temp,
            "maxStreak": streak.max,
            "lastWorkoutDate": Timestamp(date: Date())
        ])
    }
    func updateMaxDistance(newDistance: Double) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "AuthError", code: 401)
        }
        
        let userRef = Firestore.firestore().collection("users").document(userId)
        
        let snapshot = try await userRef.getDocument()
        let currentMax = snapshot.data()?["maxDistance"] as? Double ?? 0
        
        // ✅ chỉ update nếu lớn hơn
        if newDistance > currentMax {
            try await userRef.updateData([
                "maxDistance": newDistance
            ])
        }
    }
    @MainActor
    func fetchYearlyStep() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Chưa đăng nhập"
            return
        }
        
        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(userId)
                .getDocument()
            
            let raw = snapshot.data()?["yearlyStep"] as? [[String: Any]] ?? []
            
            self.yearlySteps = raw.compactMap { dict -> StepCount? in
                guard
                    let label = dict["label"] as? String,
                    let dateStr = dict["date"] as? String,
                    let steps = dict["steps"] as? Int,
                    let date = formatterYear.date(from: dateStr)
                else {
                    return nil
                }
                
                return StepCount(
                    label: label,
                    steps: steps,
                    date: date
                )
            }
            
            // Sắp xếp từ tháng 1 → 12
            self.yearlySteps.sort {
                ($0.label as NSString).integerValue <
                    ($1.label as NSString).integerValue
            }
            print(self.yearlySteps)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    @MainActor
    func fetchMonthlySteps() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "ログインしていない"
            return
        }
        
        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(userId)
                .getDocument()
            
            // Lấy mảng steps
            let raw = snapshot.data()?["monthlySteps"] as? [[String: Any]] ?? []
            
            // Xác định tháng hiện tại
            let calendar = Calendar.current
            let today = Date()
            let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
            let monthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthStart)!
            
            // Map và lọc ngày trong tháng
            self.monthlyData = raw.compactMap { dict -> StepCount? in
                guard
                    let label = dict["label"] as? String,
                    let dateStr = dict["date"] as? String,
                    let steps = dict["steps"] as? Int,
                    let date = formatter.date(from: dateStr)
                else {
                    return nil  // bỏ qua phần tử lỗi
                }
                
                if date >= monthStart && date <= monthEnd {
                    return StepCount(label: label,steps: steps, date: date)  // đúng kiểu StepCountMonth
                } else {
                    return nil
                }
            }
            
            // Sắp xếp theo ngày
            self.monthlyData.sort { $0.date < $1.date }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    @MainActor
    func fetchWeeklySteps() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Chưa login"
            return
        }
        
        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(userId)
                .getDocument()
            
            // Lấy mảng object
            let raw = snapshot.data()?["weeklySteps"] as? [[String: Any]] ?? []
            
            // Map ra StepCount
            self.weeklyData = raw.compactMap { dict in
                guard let label = dict["label"] as? String,
                      let dateStr = dict["date"] as? String,
                      let steps = dict["steps"] as? Int,
                      let date = formatter.date(from: dateStr) else {
                    return nil
                }
                return StepCount(label: label, steps: steps, date: date)
            }
            
            // Sắp xếp tuần: 日 → 土
            let order = ["日", "月", "火", "水", "木", "金", "土"]
            self.weeklyData.sort { a, b in
                guard let i = order.firstIndex(of: a.label),
                      let j = order.firstIndex(of: b.label) else { return false }
                return i < j
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func updateRunRecord(steps:Int)async throws{
        guard let userId = Auth.auth().currentUser?.uid else {
            return
        }
        do{
            let docRef = Firestore.firestore().collection("users").document(userId)
            let snapshot = try await docRef.getDocument()
            
            // Lấy mảng object
            var weeklySteps = snapshot.data()?["weeklySteps"] as? [[String: Any]] ?? []
            var weekMaxStep = snapshot.data()?["weekMaxStep"] as? Int ?? 0
            // Tìm ngày hôm nay và cập nhật steps
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let todayString = formatter.string(from: Date())
            if let index = weeklySteps.firstIndex(where: { $0["date"] as? String == todayString }) {
                // Lấy giá trị cũ, ép kiểu Int, nếu nil thì mặc định 0
                let currentSteps = weeklySteps[index]["steps"] as? Int ?? 0
                weeklySteps[index]["steps"] = currentSteps + steps
            }
            weekMaxStep += steps
            
            try await docRef.updateData([
                "weeklySteps": weeklySteps,
                "weekMaxStep": weekMaxStep
            ])
            
            
        }
        catch {
            errorMessage = error.localizedDescription
        }
    }
    func updateRunRecordMonth(steps:Int) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let docRef = Firestore.firestore()
            .collection("users")
            .document(userId)
        
        do {
            let snapshot = try await docRef.getDocument()
            
            // Lấy mảng monthlySteps
            var monthlySteps = snapshot.data()?["monthlySteps"] as? [[String: Any]] ?? []
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let today = Date()
            let todayString = formatter.string(from: today)
            
            let labelFormatter = DateFormatter()
            labelFormatter.dateFormat = "dd"
            let todayLabel = labelFormatter.string(from: today)
            
            let addSteps = steps
            
            if let index = monthlySteps.firstIndex(where: {
                $0["date"] as? String == todayString
            }) {
                // 🔁 Có ngày hôm nay → cộng steps
                let currentSteps = monthlySteps[index]["steps"] as? Int ?? 0
                monthlySteps[index]["steps"] = currentSteps + addSteps
            } else {
                // ➕ Chưa có → tạo mới
                let newDay: [String: Any] = [
                    "date": todayString,
                    "label": todayLabel,
                    "steps": addSteps
                ]
                monthlySteps.append(newDay)
            }
            
            try await docRef.updateData([
                "monthlySteps": monthlySteps
            ])
            
        } catch {
            
        }
    }
    func updateYearlyStepByMonth(steps:Int) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let docRef = Firestore.firestore()
            .collection("users")
            .document(userId)
        
        do {
            let snapshot = try await docRef.getDocument()
            var yearlySteps = snapshot.data()?["yearlyStep"] as? [[String: Any]] ?? []
            
            let today = Date()
            let calendar = Calendar.current
            let year = calendar.component(.year, from: today)
            let month = calendar.component(.month, from: today)
            
            // date luôn là ngày 01 của tháng hiện tại
            let fixedDateString = String(format: "01/%02d/%d", month, year)
            let monthLabel = String(format: "%02d", month)
            let addSteps = steps
            if let index = yearlySteps.firstIndex(where: {
                $0["date"] as? String == fixedDateString
            }) {
                // 🔁 Có tháng rồi → cộng steps
                let currentSteps = yearlySteps[index]["steps"] as? Int ?? 0
                yearlySteps[index]["steps"] = currentSteps + addSteps
            } else {
                // ➕ Chưa có → tạo tháng mới
                let newMonth: [String: Any] = [
                    "date": fixedDateString,
                    "label": monthLabel,
                    "steps": addSteps
                ]
                yearlySteps.append(newMonth)
            }
            
            try await docRef.updateData([
                "yearlyStep": yearlySteps
            ])
            
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    func getCurrentWeekDates() -> [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1 // ✅ Sunday
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 3600)! // JST
        
        let now = Date()
        
        // weekday: 1 = Sunday, 2 = Monday, ...
        let weekday = calendar.component(.weekday, from: now)
        
        // Tính số ngày cần lùi để về Chủ nhật
        let diffToSunday = 1 - weekday
        
        guard let sunday = calendar.date(byAdding: .day, value: diffToSunday, to: now) else {
            return []
        }
        
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        
        var days: [String] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: sunday) {
                days.append(formatter.string(from: date))
            }
        }
        print("Hello \(days)")
        return days
    }
    
    func updateWeeklyStepsDates(
        userRef: DocumentReference,
        weeklySteps: [[String: Any]],
        completion: ((Error?) -> Void)? = nil
    ) {
        let dates = getCurrentWeekDates()
        let labels = ["月", "火", "水", "木", "金", "土", "日"] // đổi nếu dùng 日→土
        
        guard weeklySteps.count == 7, dates.count == 7 else {
            completion?(NSError(domain: "InvalidWeeklySteps", code: 0))
            return
        }
        
        let updated: [[String: Any]] = weeklySteps.enumerated().map { index, item in
            var newItem = item           // giữ steps
            newItem["date"] = dates[index]
            newItem["label"] = labels[index]
            return newItem
        }
        
        userRef.updateData([
            "weeklySteps": updated
        ]) { error in
            completion?(error)
        }
    }
    @MainActor
    func fetchUserData()async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()
        
        let data = snapshot.data() ?? [:]
        
        self.userData = UserData(
            maxDisTance: data["maxDistance"] as? Double ?? 0.0,
            maxStreak: data["maxStreak"] as? Int ?? 0,
            individual: data["individual"] as? Int ?? 0,
            community: data["community"] as? Int ?? 0,
            weekMaxStep: data["weekMaxStep"] as? Int ?? 0
        )
    }
    //    Calendar Page
    var stepsByDate: [String: Int] {
        Dictionary(
            uniqueKeysWithValues: historySteps.map {
                ($0.date, $0.steps)
            }
        )
    }
    @MainActor
    func fetchHistorySteps() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        do {
            let doc = try await Firestore.firestore()
                .collection("users")
                .document(uid)
                .getDocument()
            
            let raw = doc.get("historySteps") as? [[String: Any]] ?? []
            
            historySteps = raw.compactMap {
                guard
                    let date = $0["date"] as? String,
                    let label = $0["label"] as? String,
                    let steps = $0["steps"] as? Int
                else { return nil }
                
                return HistoryStep(
                    date: date,
                    label: label,
                    steps: steps
                )
            }
            
        } catch {
            print("❌ fetchHistorySteps error:", error)
        }
    }
    func updateProgress(for challengeId: String, steps: Int) async throws {
        let challengeRef = Firestore.firestore().collection("communityChallenges").document(challengeId)
            print("❌ Không lấy được progress hiện tại\(challengeId)")
           // 1. Lấy dữ liệu hiện tại
           let doc = try await challengeRef.getDocument()
          
        guard let data = doc.data() else {
            print("❌ Document không có data")
            return
        }

        guard let challenge = data["challenge"] as? [String: Any] else {
            print("❌ Không có field challenge:", data)
            return
        }

        guard let oldProgress = challenge["progress"] as? Int else {
            print("❌ Không có progress trong challenge:", challenge)
            return
        }
           
           // 2. Cộng thêm
           let newProgress = oldProgress + steps
           
           // 3. Update lại Firestore
           try await challengeRef.updateData([
               "challenge.progress": newProgress
           ])
           
           print("✅ Updated progress: \(oldProgress) + \(steps) = \(newProgress)")
    }
    func todayDateAndLabel() -> (date: String, label: String) {
        let now = Date()
        let calendar = Calendar(identifier: .gregorian)

        // 1️⃣ date: yyyy-MM-dd
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: now)

        // 2️⃣ label: thứ (月 火 水 木 金 土 日)
        let weekday = calendar.component(.weekday, from: now)
        let japaneseWeekdays = ["日", "月", "火", "水", "木", "金", "土"]
        let label = japaneseWeekdays[weekday - 1]

        return (dateString, label)
    }
    func appendHistoryStepSafe(
        date: String,
        label: String,
        steps: Int
    ) async throws {

        guard let uid = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let ref = db.collection("users").document(uid)

        let snap = try await ref.getDocument()
        var history = snap.get("historySteps") as? [[String: Any]] ?? []

        var didUpdate = false

        // 🔁 Duyệt để tìm date trùng
        for index in history.indices {
            if history[index]["date"] as? String == date {

                let oldSteps = history[index]["steps"] as? Int ?? 0
                history[index]["steps"] = oldSteps + steps
                didUpdate = true

                print("🔁 Updated steps:", oldSteps, "+", steps, "=", oldSteps + steps)
                break
            }
        }

        // ➕ Nếu chưa có date thì append mới
        if !didUpdate {
            let newItem: [String: Any] = [
                "date": date,
                "label": label,
                "steps": steps
            ]
            history.append(newItem)
            print("➕ Appended new date:", newItem)
        }

        // 🔥 Update Firestore
        try await ref.updateData([
            "historySteps": history
        ])

        print("✅ historySteps saved successfully")
    }
    
    
    
    
}
