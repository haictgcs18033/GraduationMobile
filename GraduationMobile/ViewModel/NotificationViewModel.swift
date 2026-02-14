//
//  NotificationViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/19.
//

import Foundation
import FirebaseAuth
import Firebase
import FirebaseFirestore
struct UserNoti: Identifiable, Codable { // ✅ Codable = Decodable + Encodable
    @DocumentID var id: String?  // optional, để lấy document ID
    let name: String
    let age: Int
    
}
struct UserNotification: Identifiable, Codable {
    @DocumentID var id: String?
    let type: String
    let fromUserId: String
    let createdAt: Date
    var isRead: Bool
}
@MainActor
class NotificationViewModel: ObservableObject {
    @Published var notifications: [UserNotification] = []
    @Published var showNotification = false
    @Published var friendInfoDict: [String: UserNoti] = [:]
    @Published var isFriendMap: [String: Bool] = [:]
    private var listener: ListenerRegistration?
    func clearNotifications(userId: String) async throws {
        let db = Firestore.firestore()
        let snapshot = try await db
            .collection("users")
            .document(userId)
            .collection("notifications")
            .getDocuments()

        let batch = db.batch()
        for doc in snapshot.documents {
            batch.deleteDocument(doc.reference)
        }

        try await batch.commit()
    }
    func listenNotificationsRealtime() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        listener = Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("notifications")
            .whereField("isRead", isEqualTo: false) // 🔴 chưa đọc
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Realtime error:", error)
                    return
                }

                self.notifications = snapshot?.documents.compactMap {
                    try? $0.data(as: UserNotification.self)
                } ?? []
            }
    }

    func stopListening() {
        listener?.remove()
    }
    func markAllAsRead() async {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            let snapshot = try? await Firestore.firestore()
                .collection("users")
                .document(uid)
                .collection("notifications")
                .whereField("isRead", isEqualTo: false)
                .getDocuments()

            let batch = Firestore.firestore().batch()
            snapshot?.documents.forEach {
                batch.updateData(["isRead": true], forDocument: $0.reference)
            }
            try? await batch.commit()
    }
    func fetchAllNotifications() async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        let snapshot = try await db
            .collection("users")
            .document(userId)
            .collection("notifications")
            .order(by: "createdAt", descending: true)
            .getDocuments()
        notifications = snapshot.documents.compactMap {
            try? $0.data(as: UserNotification.self)
        }
    }
    func listenNotificationsRealtimeSheet() {
        guard let myId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        db.collection("users").document(myId)
            .collection("notifications")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let snapshot = snapshot else { return }
                self.notifications = snapshot.documents.compactMap { try? $0.data(as: UserNotification.self) }
            }
    }
    // 2. Chấp nhận lời mời
    func acceptFriendRequest(from friendId: String,notificationId:String) {
        print("Chay di oc cho")
            guard let myId = Auth.auth().currentUser?.uid else { return }
            let db = Firestore.firestore()
            let batch = db.batch()
            let myRef = db.collection("users").document(myId).collection("friends").document(friendId)
            batch.setData(["status": "accepted"], forDocument: myRef,merge: true)
            let friendRef = db.collection("users").document(friendId).collection("friends").document(myId)
            batch.setData(["status": "accepted"], forDocument: friendRef,merge: true)
//            // 3️⃣ Xoá notification
            let notifRef = db.collection("users").document(myId)
                .collection("notifications").document(notificationId)
            batch.deleteDocument(notifRef)
            batch.commit()
    }
    func rejectFriendRequest(from friendId: String, notificationId: String) {
        print("Chay di oc cho 2")
        guard let myId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        let batch = db.batch()
        let myRef = db.collection("users").document(myId).collection("friends").document(friendId)
        batch.updateData(["status": "rejected"], forDocument: myRef)
        let friendRef = db.collection("users").document(friendId).collection("friends").document(myId)
        batch.updateData(["status": "rejected"], forDocument: friendRef)
//            // 3️⃣ Xoá notification
        let notifRef = db.collection("users").document(myId)
            .collection("notifications").document(notificationId)
        batch.deleteDocument(notifRef)
        batch.commit()
    }

    func getfriend(friendId: String) async -> UserNoti? {
        if let user = friendInfoDict[friendId] {
            return user // đã có cache
        }
        let db = Firestore.firestore()
        let doc = try? await db.collection("users").document(friendId).getDocument()
        if let doc = doc, let user = try? doc.data(as: UserNoti.self) {
            DispatchQueue.main.async {
                self.friendInfoDict[friendId] = user
            }
            return user
        }
        return nil
    }
    func isFriend(friendId: String) async throws -> Bool {
        guard let myId = Auth.auth().currentUser?.uid else { return false }

        let doc = try await Firestore.firestore()
            .collection("users")
            .document(myId)
            .collection("friends")
            .document(friendId)
            .getDocument()
        
        guard
            doc.exists,
            let status = doc.data()?["status"] as? String
        else {
            return false
        }
        return status == "accepted"
    }
    func loadFriendStatus(notification: UserNotification) async {
           guard let id = notification.id else { return }

           do {
               let isFriend = try await isFriend(friendId: notification.fromUserId)
               isFriendMap[id] = isFriend
           } catch {
               print("❌ Check friend error:", error)
               isFriendMap[id] = false
           }
       }

   
}
