//
//  CommunityService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/30.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
struct UserCom: Identifiable, Codable ,Hashable{
    @DocumentID var id: String?
    let name: String
    let age: Int
    let ageGroup: String
    let area: String
    let level:String
    let avatarUrl: String
}
enum FriendStatus: String {
    case none
    case pending
    case requested
    case accepted
}
@MainActor
class CommunityService : ObservableObject{
    @Published var friendId = ""
    @Published var userCom:[UserCom] = []
    @Published var userComLevel:[UserCom] = []
    @Published var userComAgeGroup:[UserCom] = []
    @Published var friendList : [UserCom] = []
    @Published var searchKey: String = ""
    @Published var userId : String = ""
    func searchUserID(byName name: String, completion: @escaping (String) -> Void) {
        Firestore.firestore().collection("users").whereField("name", isEqualTo: name).getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching user: \(error)")
                completion("Not Found")
                return
            }
            
            guard let documents = snapshot?.documents, let doc = documents.first else {
                completion("Not Found")
                return
            }
            
            completion(doc.documentID)
        }
    }
    func fetchUsersSameAgeAndRegion(
        ageGroup: String,
        area: String,
        level:String
    ) async throws  {
     
        guard let currentUid = Auth.auth().currentUser?.uid else {
            return
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .whereField("ageGroup", isEqualTo: ageGroup)
            .whereField("area", isEqualTo: area)
//            .whereField("level", isEqualTo: level)
            .getDocuments()
        let users = snapshot.documents
            .filter { $0.documentID != currentUid }
            .compactMap {
                try? $0.data(as: UserCom.self)
            }
        self.userCom = users
        self.userComLevel = users.filter { $0.level == level }
        self.userComAgeGroup = users.filter{$0.ageGroup == ageGroup}
    }
    func fetchAllFriendsUsers() async throws  {
        guard let myId = Auth.auth().currentUser?.uid else { return  }

        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(myId)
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
   
}
