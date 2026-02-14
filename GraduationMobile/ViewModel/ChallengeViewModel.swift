//
//  ChallengeViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/16.
//

import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore
// Struct ChallengeTask nâng cao với progress và exp
enum ChallengeDifficulty: String {
    case easy = "簡単"
    case medium = "中"
    case hard = "難"
}
struct ChallengeTask: Identifiable {
    let id = UUID()
    let difficulty: ChallengeDifficulty
    let targetSteps: Int
    var progress: Int = 0

    var exp: Int {
        switch difficulty {
        case .easy: return 10
        case .medium: return 20
        case .hard: return 50
        }
    }
}
struct CommunityChallenge: Identifiable {
    let id: String
    let title: String
    let step: Int
    let progress: Int
    let level: String
    let week: Int
    let leftTime:Int
    let exp:Int

}
class ChallengeViewModel: ObservableObject{
    @Published var challengeTask : [ChallengeTask] = []
    @Published var errorMessage: String?
    // Hàm tạo 3 nhiệm vụ dựa trên weekMaxStep
    @Published var challenges: [CommunityChallenge] = []
    @Published var challengeEasy:Int = 0
    @Published var challengeMedium:Int = 0
    @Published var challengeHard:Int = 0
    @Published var isEasyRunning: Bool = false
    @Published var isMediumRunning:Bool = false
    @Published var isHardRunning:Bool = false
   
    @Published var userLevel:String?
    func commitEasyChallenge(
        steps: Int,
        target: Int
    ) {
        print("EASY RUN")
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let safeSteps = min(steps, target)

        let userRef = Firestore.firestore()
            .collection("users")
            .document(uid)

        // 🔹 Cộng dồn challengeEasy
        userRef.setData([
            "challengeEasy": FieldValue.increment(Int64(safeSteps))
        ], merge: true)

        if let index = challengeTask.firstIndex(where: { $0.difficulty == .easy }) {
            challengeTask[index].progress = safeSteps
        }
    }
    func commitMediumChallenge(
        steps: Int,
        target: Int
    ) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let safeSteps = min(steps, target)

        let userRef = Firestore.firestore()
            .collection("users")
            .document(uid)

        // 🔹 Cộng dồn challengeEasy
        userRef.setData([
            "challengeMedium": FieldValue.increment(Int64(safeSteps))
        ], merge: true)

        if let index = challengeTask.firstIndex(where: { $0.difficulty == .medium }) {
            challengeTask[index].progress = safeSteps
        }
    }
    func commitHardChallenge(
        steps: Int,
        target: Int
    ) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let safeSteps = min(steps, target)

        let userRef = Firestore.firestore()
            .collection("users")
            .document(uid)

        // 🔹 Cộng dồn challengeEasy
        userRef.setData([
            "challengeHard": FieldValue.increment(Int64(safeSteps))
        ], merge: true)

        if let index = challengeTask.firstIndex(where: { $0.difficulty == .hard }) {
            challengeTask[index].progress = safeSteps
        }
    }
    func fetchChallengeEasy() {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            Firestore.firestore()
                .collection("users")
                .document(uid)
                .addSnapshotListener { snapshot, _ in
                    self.challengeEasy = snapshot?.data()?["challengeEasy"] as? Int ?? 0
                }
    }
    func fetchChallengeMedium() {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            Firestore.firestore()
                .collection("users")
                .document(uid)
                .addSnapshotListener { snapshot, _ in
                    self.challengeMedium = snapshot?.data()?["challengeMedium"] as? Int ?? 0
                }
    }
    func fetchChallengeHard() {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            Firestore.firestore()
                .collection("users")
                .document(uid)
                .addSnapshotListener { snapshot, _ in
                    self.challengeHard = snapshot?.data()?["challengeHard"] as? Int ?? 0
                }
    }
    
    @MainActor
    func generateChallengeTasks() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        do {
            let docRef = Firestore.firestore().collection("users").document(userId)
            let snapshot = try await docRef.getDocument()
            let weekMaxStep = snapshot.data()?["weekMaxStepChallenge"] as? Int ?? 0

            guard weekMaxStep > 0 else {
                let easyTarget = Int(Double(500 * 1.05))
                let mediumTarget = Int(Double(500 * 1.1))
                let hardTarget = Int(Double(500 * 1.2))
                let progressMap = await fetchChallengeProgress()
                challengeTask = [
                    ChallengeTask(
                        difficulty: .easy,
                        targetSteps: easyTarget,
                        progress: progressMap[.easy] ?? 0
                    ),
                    ChallengeTask(
                        difficulty: .medium,
                        targetSteps: mediumTarget,
                        progress: progressMap[.medium] ?? 0
                    ),
                    ChallengeTask(
                        difficulty: .hard,
                        targetSteps: hardTarget,
                        progress: progressMap[.hard] ?? 0
                    )
                ]
                return
            }

            // 1️⃣ tạo target
            let easyTarget = weekMaxStep + Int(Double(weekMaxStep) * 0.05)
            let mediumTarget = weekMaxStep + Int(Double(weekMaxStep) * 0.1)
            let hardTarget = weekMaxStep + Int(Double(weekMaxStep) * 0.2)

            // 2️⃣ lấy progress hiện tại
            let progressMap = await fetchChallengeProgress()

            // 3️⃣ gộp target + progress
            challengeTask = [
                ChallengeTask(
                    difficulty: .easy,
                    targetSteps: easyTarget,
                    progress: progressMap[.easy] ?? 0
                ),
                ChallengeTask(
                    difficulty: .medium,
                    targetSteps: mediumTarget,
                    progress: progressMap[.medium] ?? 0
                ),
                ChallengeTask(
                    difficulty: .hard,
                    targetSteps: hardTarget,
                    progress: progressMap[.hard] ?? 0
                )
            ]

        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func fetchChallengeProgress() async -> [ChallengeDifficulty: Int] {
        guard let uid = Auth.auth().currentUser?.uid else { return [:] }

        do {
            let doc = try await Firestore.firestore()
                .collection("users")
                .document(uid)
                .getDocument()

            return [
                .easy: doc.get("challengeEasy") as? Int ?? 0,
                .medium: doc.get("challengeMedium") as? Int ?? 0,
                .hard: doc.get("challengeHard") as? Int ?? 0
            ]

        } catch {
            return [:]
        }
    }

    @MainActor
    func fetchChallenges(for userId: String) {
        let db = Firestore.firestore()
        db.collection("communityChallenges")
            .whereField("userId", isEqualTo: userId)
//            .order(by: "challenge.createdAt", descending: true)
            .getDocuments { snapshot, error in
                
                if let error = error {
                    print("❌ Firestore error:", error)
                    return
                }
                
                self.challenges = snapshot?.documents.compactMap { doc in
                    let data = doc.data()
                    
                    guard
                        let challenge = data["challenge"] as? [String: Any],
                        let title = challenge["title"] as? String,
                        let step = challenge["step"] as? Int,
                        let progress = challenge["progress"] as? Int,
                        let level = challenge["level"] as? String,
                        let week = challenge["week"] as? Int,
                        let leftTime = challenge["leftTime"] as? Int,
                        let exp = challenge["exp"] as? Int
                      
                    else {
                        print("⚠️ Parse failed:\(userId) & ", doc.documentID)
                        return nil
                    }
                    
                    return CommunityChallenge(
                        id: doc.documentID,
                        title: title,
                        step: step,
                        progress: progress,
                        level: level,
                        week: week,
                        leftTime: leftTime,
                        exp: exp
                    )
                } ?? []
            }
    }
    func getWeekNumber(_ date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.weekOfYear, from: date)
    }
    @MainActor
    func assignExistingChallengeByLevel(userLevel: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let currentWeek = getWeekNumber(Date())

        // 1️⃣ Check: user đã có challenge tuần này chưa
        let userSnapshot = try await db.collection("communityChallenges")
            .whereField("userId", isEqualTo: userId)
            .whereField("challenge.week", isEqualTo: currentWeek)
            .limit(to: 1)
            .getDocuments()

        if !userSnapshot.documents.isEmpty {
            print("⏭ User đã có challenge tuần \(currentWeek) → skip")
            return
        }

        // 2️⃣ Tìm challenge theo level + week
        let challengeSnapshot = try await db.collection("communityChallenges")
            .whereField("challenge.level", isEqualTo: userLevel)
            .whereField("challenge.week", isEqualTo: currentWeek)
            .limit(to: 1)
            .getDocuments()

        guard let doc = challengeSnapshot.documents.first else {
            print("ℹ️ Không có challenge cho level \(userLevel)")
            return
        }

        // 3️⃣ Lấy challenge content
        guard let challenge = doc.data()["challenge"] as? [String: Any] else {
            print("❌ Challenge data lỗi")
            return
        }

        // 4️⃣ Gán challenge cho user
        try await db.collection("communityChallenges").addDocument(data: [
            "userId": userId,
            "challenge": challenge,
        ])

        print("✅ User mới đã join challenge level \(userLevel)")
    }

    @MainActor
    func fetchUserLevel() async throws  {
        guard let userId = Auth.auth().currentUser?.uid else {return}
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(userId).getDocument()
        let data = snapshot.data()!
        self.userLevel = data["level"] as? String ?? ""
      
    }
//    Update individual CHallenge
    func updateIndividualCount() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        // Sử dụng increment để tăng giá trị lên 1 một cách an toàn
        // Tránh lỗi xung đột dữ liệu nếu người dùng nhấn quá nhanh
        db.collection("users").document(userId).updateData([
            "individual": FieldValue.increment(Int64(1))
        ]) { error in
            if let error = error {
                print("❌ Error: \(error.localizedDescription)")
            } else {
                print("✅ success!")
            }
        }
    }
    func updateCommunityChallenge(){
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        // Sử dụng increment để tăng giá trị lên 1 một cách an toàn
        // Tránh lỗi xung đột dữ liệu nếu người dùng nhấn quá nhanh
        db.collection("users").document(userId).updateData([
            "community": FieldValue.increment(Int64(1))
        ]) { error in
            if let error = error {
                print("❌ Error: \(error.localizedDescription)")
            } else {
                print("✅ success!")
            }
        }
    }
    
   
    
    
    
}
