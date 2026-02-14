//
//  CommunityOnlineViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/02/10.
//

import Foundation
import FirebaseDatabase
import FirebaseAuth
import FirebaseFirestore
final class CommunityOnlineViewModel: ObservableObject {
    @Published var activeUserIds: Set<String> = []
    @Published var activities: [String: String] = [:]
    
    private let ref = Database.database().reference()
    private var handle: DatabaseHandle?
    
    // Danh sách ID cùng Level/Area được truyền từ kết quả fetch Firestore
    private var targetUserIds: [String] = []

    /// Bước 1: Nhận danh sách ID từ View sau khi fetch Firestore thành công
    func setTargetUsers(users: [UserCom]) {
        self.targetUserIds = users.compactMap { $0.id }
        startObserving()
    }

    /// Bước 2: Lắng nghe Realtime DB
     func startObserving() {
        // Clear observer cũ nếu có
        stopObserving()

        handle = ref.child("userPresence").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            
            var currentOnline = Set<String>()
            var currentActivities: [String: String] = [:]
            let myUid = Auth.auth().currentUser?.uid

            for child in snapshot.children {
                guard let snap = child as? DataSnapshot else { continue }
                let uid = snap.key
                
                // Chỉ xử lý nếu ID này nằm trong nhóm "Cùng trình độ" và không phải là mình
                if self.targetUserIds.contains(uid) && uid != myUid {
                    guard let data = snap.value as? [String: Any] else { continue }
                    
                    let isOnline = data["online"] as? Bool ?? false
                    if isOnline {
                        currentOnline.insert(uid)
                    }
                    
                    if let activity = data["activity"] as? String {
                        currentActivities[uid] = activity
                    }
                }
            }

            DispatchQueue.main.async {
                self.activeUserIds = currentOnline
                self.activities = currentActivities
            }
        }
    }

    func stopObserving() {
        if let handle {
            ref.child("userPresence").removeObserver(withHandle: handle)
        }
    }

    deinit {
        stopObserving()
    }
}
