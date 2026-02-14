//
//  AppState.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/09.
//

import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth
struct Plan {
    var title: String
    var sessions: [String]
}
@MainActor
class AppState: ObservableObject {
    static let shared = AppState()
    @Published var navigateToStreak: Bool = false
    @Published var pendingNavigation: String? = nil
    @Published var isAppReady = false
    @Published  var selectedOption = "ダイエット"
    @Published  var pickerValue = "ダイエット"
    @Published  var activeTab:Tab = .practice
    @Published var currentStep = "done"
    @Published var currentUserTakeImage:AppUserInfo?
//    For setting achievement
    @Published  var birthYear = 1998
    @Published  var birthMonth = 1
    @Published  var birthDay = 1
    @Published var age: Int = 0
    @Published var gender:String = "男性"
    @Published var genderError:String? = nil
    @Published var weight:String = ""
    @Published var weightError:String? = nil
    @Published  var weightLost = 3
    @Published  var month = "1ヶ月"
    @Published  var year = "1年"
    @Published var countSession = 3
    @Published  var timeRunning = 30
    @Published var countSessionMarathon = 2
    @Published var timeRunningMarathon = 60
    @Published var errorAchievement = ""
    @Published var errorAchievementMarathon = ""
    @Published var showError = false
    @Published var level = ""
//    CHallenge Running
    @Published var isChallengeRunning = false
    @Published var challengeIndex = 0
//    Session Run
    @Published var sessionRun:String = ""
//    Individual Lock
    @Published var lockEasy: Bool = false
    @Published var lockMedium:Bool = false
    @Published var lockHard:Bool = false
//    User Area
    @Published var userArea = ""
//    ========ENd ======
    func fetchUser(userId: String) async throws  {
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(userId).getDocument()
        
        let data = snapshot.data()!
        
        self.currentUserTakeImage = AppUserInfo(
            id: snapshot.documentID,
            name: data["name"] as? String ?? "",
            email: data["email"] as? String ?? "",
            age: data["age"] as? Int ?? 0,
            avatar: data["avatarUrl"] as? String ?? ""
        )
      
    }
    func calculateAge() {
          var comp = DateComponents()
          comp.year = birthYear
          comp.month = birthMonth
          comp.day = birthDay

          guard let birthDate = Calendar.current.date(from: comp) else {
              age = 0
              return
          }

          let today = Date()
          age = Calendar.current
              .dateComponents([.year], from: birthDate, to: today)
              .year ?? 0
      }
    func validateWeight() -> Bool {
        var isValid = true

       
        // Weight
        if weight.isEmpty {
            weightError = "体重を入力してください"
            isValid = false
        } else if let value = Double(weight), value > 0 {
            weightError = nil
        } else {
            weightError = "体重は正しい数字で入力してください"
            isValid = false
        }

        return isValid
    }
    func validateAchievement()-> Bool{
        var isValid = true
        if weightLost < 1{
            errorAchievement = "目標入力してください"
            showError = true
            isValid = false
        }
        if timeRunning < 30{
            errorAchievement = "ランニング時間を力してください"
            showError = true
            isValid = false
        }
        if countSession < 3{
            errorAchievement = "週のランニング頻度を3日以上選択してください。"
            showError = true
            isValid = false
        }
        return isValid
    }
    func validateAchievementMarathon()-> Bool{
        var isValid = true
        if countSession < 2{
            errorAchievementMarathon = "週のランニング頻度を2日以上選択してください。"
            showError = true
            isValid = false
        }
        return isValid
    }
    func removeSession(sessionIndex: Int) async throws {

        guard let uid = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)

        let snapshot = try await userRef.getDocument()

        guard
            let data = snapshot.data(),
            let planArray = data["plan"] as? [[String: Any]]
        else {
            print("❌ Không lấy được plan")
            return
        }

        var plans = planArray.compactMap { PracticePlan(dictionary: $0) }

        print("🎯 Session index cần xoá:", sessionIndex)

        for planIndex in plans.indices {

            if plans[planIndex].sessions.indices.contains(sessionIndex) {

                let removed = plans[planIndex].sessions[sessionIndex]
                plans[planIndex].sessions.remove(at: sessionIndex)

                print("✅ Đã xoá session:", removed)
                print("📦 Trong plan:", plans[planIndex].title)

            } else {
                print("⚠️ Plan \(plans[planIndex].title) không có session index \(sessionIndex)")
            }
        }

        let updatedPlans = plans.map { $0.toDictionary() }

        print("🚀 Chuẩn bị update Firestore")
        try await userRef.updateData([
            "plan": updatedPlans
        ])

        print("🎉 Firestore update SUCCESS")
    }
    @MainActor
    func fetchUserArea() async throws  {
        guard let userId = Auth.auth().currentUser?.uid else {return}
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(userId).getDocument()
        let data = snapshot.data()!
        self.userArea = data["area"] as? String ?? ""
    }
    
    
    
}
