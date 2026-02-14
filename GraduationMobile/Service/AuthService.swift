//
//  AuthService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/28.
//
import SwiftUI
import Firebase
import FirebaseAuth
struct AppUser: Identifiable {
    let id: String
    let email: String
    var hasSetupProfile: Bool
}
@MainActor
class AuthService:ObservableObject{
    static let shared = AuthService()
    @Published var userSession:FirebaseAuth.User?
  
    @Published var hasSetupProfile = false
    @Published var user:AppUser?
    @Published var isLoading: Bool = false
    private var authListener: AuthStateDidChangeListenerHandle?
    private var userListener: ListenerRegistration?
    @EnvironmentObject var vm : AppState
    init(){
//          self.userSession = Auth.auth().currentUser
       listenAuthState()
    }
    deinit {
        if let authListener {
            Auth.auth().removeStateDidChangeListener(authListener)
        }
    }
    private func listenAuthState() {
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else {return}
            Task { @MainActor in
                self.userSession = user
                if let user = user {
                    self.listenUser(uid: user.uid) // 🔥 QUAN TRỌNG
                } else {
                    self.userListener?.remove()
                    self.userListener = nil
                    self.user = nil
                    self.hasSetupProfile = false
                }
            }
            
           
        }
    }
    
   
    private let db = Firestore.firestore()
    
    func listenUser(uid: String) {
        userListener?.remove()
        userListener = db.collection("users")
            .document(uid)
            .addSnapshotListener {[weak self] snapshot, error in
                
                guard let self,let data = snapshot?.data() else {
//                    DispatchQueue.main.async {
//                        self.user = nil
//                    }
                    return
                }
                Task{ @MainActor in
                    let user = AppUser(
                        id: uid,
                        email: data["email"] as? String ?? "",
                        hasSetupProfile: data["hasSetupProfile"] as? Bool ?? false
                    )
                    self.user = user
                    self.hasSetupProfile = user.hasSetupProfile
                    print("Chạy:\(self.user)")
                }
                
            }
        
    }
    @MainActor
    func login(withEmail email: String,password :String )async throws{
        do{
            isLoading = true
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.userSession = result.user
            listenUser(uid: result.user.uid)
            isLoading = false
            PresenceService.shared.setOnline()
        }catch{
            print("DEBUG:: Failed to create user with error \(error.localizedDescription)")
            isLoading = false
            throw error
        }
        
    }
    func createUserIfNeeded(user: User,userName : String , prefecture:String) async throws {
        let db = Firestore.firestore()
        try await db.collection("users")
            .document(user.uid)
            .setData([
                "email": user.email ?? "",
                "hasSetupProfile": false,
                "createdAt": FieldValue.serverTimestamp(),
                "name" : userName,
                "area": prefecture,
                "plan" : []
            ])
    }
    func fetchUserSetupStatus(uid: String) async throws -> Bool {
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users")
            .document(uid)
            .getDocument()
        return snapshot.data()?["hasSetupProfile"] as? Bool ?? false
    }
    @MainActor
    func createUser(withEmail email:String, password:String,username:String,selectedPrefecture:String)async throws{
        do{
            isLoading = true
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            //            self.userSession = result.user
            // 🔥 isNewUser = true tại đây
            self.hasSetupProfile = false
            try await createUserIfNeeded(user: result.user,userName: username,prefecture: selectedPrefecture)
            isLoading = false
            print("DEBUG:: Created user \(result.user.uid)")
        }catch{
            print("DEBUG:: Failed to create user with error \(error.localizedDescription)")
            isLoading = false
        }
    }
    @MainActor
    func signOut(){
        // 1. Cập nhật offline trước khi sign out
        PresenceService.shared.setOffline()
        try? Auth.auth().signOut()
        userSession = nil
    }
}
