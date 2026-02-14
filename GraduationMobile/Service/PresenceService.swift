//
//  PresenceService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/25.
//

import Foundation
import FirebaseDatabase
import FirebaseAuth

@MainActor
final class PresenceService {
    static let shared = PresenceService()
    
    private let ref = Database.database().reference()
    private var presenceRef: DatabaseReference?
    init() {
        observeConnection()
    }
    func setOnlineRunning(activity: String = "idle") {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let presenceRef = ref.child("userPresence").child(uid)
        
        presenceRef.setValue([
            "online": true,
            "activity": activity,
            "updatedAt": ServerValue.timestamp()
        ])
        
        // ⛔ App crash / kill / disconnect
        presenceRef.onDisconnectSetValue([
            "online": false,
            "updatedAt": ServerValue.timestamp()
        ])
    }
    func setOfflineRunning(){
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let presenceRef = ref.child("userPresence").child(uid)
        presenceRef.updateChildValues([
            "activity": NSNull(),
            "updatedAt": ServerValue.timestamp()
        ])
    }
    
    // MARK: - Lắng nghe trạng thái kết nối với Realtime DB
    private func observeConnection() {
        let connectedRef = Database.database().reference(withPath: ".info/connected")
        connectedRef.observe(.value) { snapshot in
            if let connected = snapshot.value as? Bool, connected {
                self.setOnline() // khi connect thành công
            } else {
                // disconnected hoặc mất mạng
                self.setOffline()
            }
        }
    }
    func setOnline() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let ref = self.ref.child("userPresence").child(uid)
        self.presenceRef = ref
        
        ref.setValue([
            "online": true,
            "lastActive": ServerValue.timestamp()
        ])
        
        // 🔥 Khi app bị kill / mất mạng
        ref.onDisconnectSetValue([
            "online": false,
            "lastActive": ServerValue.timestamp()
        ])
    }
    
    func setOffline() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        ref.child("userPresence").child(uid).updateChildValues([
            "online": false,
            "lastActive": ServerValue.timestamp()
        ])
    }
}
