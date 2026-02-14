//
//  FriendViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/19.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
struct FriendInfo: Identifiable, Codable {
    var id = UUID()
    var ageGroup: String
    var area: String
    var community: Int
    var individual: Int
    var maxStreak: Int
    var level: String
}
@MainActor
class FriendViewModel:ObservableObject{
    private let db = Firestore.firestore()
    @Published var friends: [String] = [] // Danh sách ID bạn bè
    @Published var friendInfo:AppUserInfo?
    @Published var friendStatus: FriendStatus = .none
    @Published var additionalInfo: FriendInfo?
    @Published var friendList : [UserCom] = []
    init(){
        self.friendInfo = nil
    }
    // 1. Gửi lời mời kết bạn
    func sendFriendRequest(to friendId: String) {
        
        guard let myId = Auth.auth().currentUser?.uid else { return }
        let batch = db.batch()
        // Ghi vào phía mình: trạng thái đang chờ
        let myRef = db.collection("users").document(myId).collection("friends").document(friendId)
        batch.setData(["status": "pending", "updatedAt": Timestamp()], forDocument: myRef)
        
        // Ghi vào phía bạn: trạng thái yêu cầu
        let friendRef = db.collection("users").document(friendId).collection("friends").document(myId)
        batch.setData(["status": "requested", "updatedAt": Timestamp()], forDocument: friendRef)
        
        // 3️⃣ 🔔 Notification cho NGƯỜI NHẬN (friendId)
        let notificationRef = db
            .collection("users")
            .document(friendId)
            .collection("notifications")
            .document()
        
        batch.setData([
            "type": "friend_request",
            "fromUserId": myId,
            "createdAt": Timestamp(),
            "isRead": false
        ], forDocument: notificationRef)
        batch.commit() { error in
            if let error = error { print("Lỗi: \(error.localizedDescription)") }
        }
    }
    func fetchFriendList(from friendId:String)async throws{

        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(friendId)
            .collection("friends")
            .whereField("status", isEqualTo: "accepted")
            .getDocuments()

        var users: [UserCom] = []

        for doc in snapshot.documents {
            let friendId = doc.documentID
            let userDoc = try await Firestore.firestore()
                .collection("users")
                .document(friendId)
                .getDocument()
            if let user = try? userDoc.data(as: UserCom.self) {
                users.append(user)
            }
        }

        self.friendList = users
    }
    // 2. Chấp nhận lời mời
    func acceptFriendRequest(from friendId: String) {
        guard let myId = Auth.auth().currentUser?.uid else { return }
        
        let batch = db.batch()
        
        let myRef = db.collection("users").document(myId).collection("friends").document(friendId)
        batch.setData(["status": "accepted"], forDocument: myRef,merge:true)
        
        let friendRef = db.collection("users").document(friendId).collection("friends").document(myId)
        batch.setData(["status": "accepted"], forDocument: friendRef,merge:true)
        batch.commit()
    }
    func fetchUser(userId: String) async throws  {
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(userId).getDocument()
        
        let data = snapshot.data()!
        
        self.friendInfo = AppUserInfo(
            id: snapshot.documentID,
            name: data["name"] as? String ?? "",
            email: data["email"] as? String ?? "",
            age: data["age"] as? Int ?? 0,
            avatar: data["avatarUrl"] as? String ?? ""
        )
    }
    func fetchFriendInfo(userId:String) async throws{
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(userId).getDocument()
        
        let data = snapshot.data()!
        self.additionalInfo = FriendInfo(
            ageGroup: data["ageGroup"] as? String ?? "未設定",
            area: data["area"] as? String ?? "未設定",
            community: data["community"] as? Int ?? 0,
            individual: data["individual"] as? Int ?? 0,
            maxStreak: data["maxStreak"] as? Int ?? 0,
            level: data["level"] as? String ?? "初心者"
        )
    }
    func listenFriendStatus(friendId: String)async throws {
        guard let myId = Auth.auth().currentUser?.uid else { return }
        Firestore.firestore()
            .collection("users")
            .document(myId)
            .collection("friends")
            .document(friendId)
            .addSnapshotListener { snapshot, _ in
                guard
                    let data = snapshot?.data(),
                    let status = data["status"] as? String,
                    let friendStatus = FriendStatus(rawValue: status)
                else {
                    DispatchQueue.main.async {
                        self.friendStatus = .none
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    self.friendStatus = friendStatus
                }
            }
    }
    func unfriend(friendId: String) {
        guard let myId = Auth.auth().currentUser?.uid else { return }
        
        let db = Firestore.firestore()
        let batch = db.batch()
        
        let myRef = db
            .collection("users")
            .document(myId)
            .collection("friends")
            .document(friendId)
        
        let friendRef = db
            .collection("users")
            .document(friendId)
            .collection("friends")
            .document(myId)
        
        batch.deleteDocument(myRef)
        batch.deleteDocument(friendRef)
        
        batch.commit()
    }
}
