//
//  UserViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/24.
//
import Foundation
import Firebase
import FirebaseAuth
struct PracticePlan:Equatable{
    let title:String
    var sessions:[String]
    var exp: Int?
    init?(dictionary: [String: Any]) {
          guard let title = dictionary["title"] as? String,
                let sessions = dictionary["sessions"] as? [String] else { return nil }
          self.title = title
          self.sessions = sessions
      }
    // ✅ Convert ngược lại để update Firestore
        func toDictionary() -> [String: Any] {
            var dict: [String: Any] = [
                "title": title,
                "sessions": sessions
            ]

            if let exp = exp {
                dict["exp"] = exp
            }

            return dict
        }
}
class UserViewModel:ObservableObject{
    @Published  var practicePlan: [PracticePlan]?
    private let db = Firestore.firestore()
    @MainActor
    func fetchPlan(uid:String)async throws{
        let snapshot = try await db.collection("users")
            .document(uid)
            .getDocument()
        guard let data = snapshot.data(),
              let planArray = data["plan"] as? [[String: Any]],
              let practiceSession = data["practiceSession"] as? Int else {
            return
        }
        let plans = planArray.compactMap { PracticePlan(dictionary: $0) }
        let rootExp = 120
        let eachExp = rootExp / practiceSession
        print("Session : \(practiceSession)")
        let plansWithExp = plans.map { plan -> PracticePlan in
                var newPlan = plan
                newPlan.exp = eachExp // gán giá trị mặc định
                return newPlan
        }
        self.practicePlan = plansWithExp
    }
}

