//
//  TimerManager.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/12.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
struct UserProfile: Codable {
    let practiceTime: Double?
}
class TimeManager:ObservableObject{
        @Published var timeRemaining: Double = 120
        @Published var isRunning = false
        private var timer: Cancellable?
        
        func start() {
            isRunning = true
            timer = Timer.publish(every: 1, on: .main, in: .common)
                .autoconnect()
                .sink { _ in
                    if self.timeRemaining > 0 {
                        self.timeRemaining -= 1
                    } else {
                        self.stop()
                    }
                }
        }
        
        func stop() {
            isRunning = false
            timer?.cancel()
            timer = nil
        }
    func fetchPracticeTime() async throws -> Double {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "NoUser", code: -1)
        }

        let doc = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()

        let user = try doc.data(as: UserProfile.self)
        return user.practiceTime ?? 0
    }
    @MainActor
    func loadPracticeTime() async {
        do {
            let time = try await fetchPracticeTime()
            self.timeRemaining = time * 60
        } catch {
            print("❌ Fetch practiceTime failed:", error)
        }
    }
}
