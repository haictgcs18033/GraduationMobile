//
//  FriendOnlineViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/25.
//

import Foundation
import FirebaseDatabase
import FirebaseAuth
import FirebaseFirestore
@MainActor
final class FriendOnlineViewModel: ObservableObject {
    @Published var onlineFriends: Set<String> = []
    @Published var friendActivities: [String: String] = [:]
    private let ref = Database.database().reference()
    private var handle: DatabaseHandle?
    private let db = Firestore.firestore()
   
    
    // MARK: - Entry point
    func startObserveFriends() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        fetchFriendIds(uid: uid) { [weak self] friendIds in
            self?.observePresence(friendIds: friendIds)
        }
    }
    
    // MARK: - 1. Fetch friends from Firestore
    private func fetchFriendIds(uid: String, completion: @escaping ([String]) -> Void) {
        db.collection("users")
            .document(uid)
            .collection("friends")
            .getDocuments { snapshot, _ in
                let ids = snapshot?.documents.map { $0.documentID } ?? []
                completion(ids)
            }
    }
    
    // MARK: - 2. Observe Realtime Database presence
    private func observePresence(friendIds: [String]) {
        handle = ref.child("userPresence").observe(.value) { snapshot in

            var onlineSet = Set<String>()
            var activityMap: [String: String] = [:]

            for child in snapshot.children {
                guard let snap = child as? DataSnapshot else { continue }

                let uid = snap.key
                guard friendIds.contains(uid),
                      let data = snap.value as? [String: Any] else { continue }

                let online = data["online"] as? Bool ?? false
                let activity = data["activity"] as? String

                if online {
                    onlineSet.insert(uid)
                }

                if let activity {
                    activityMap[uid] = activity
                }
            }

            self.onlineFriends = onlineSet
            self.friendActivities = activityMap
        }
    }
    
    deinit {
        if let handle {
            ref.child("userPresence").removeObserver(withHandle: handle)
        }
    }
}
