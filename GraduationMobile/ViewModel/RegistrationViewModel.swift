//
//  RegistationViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/27.
//

import Foundation
import SwiftUI
import Firebase
import FirebaseAuth
import FirebaseStorage
struct AppUserInfo :Identifiable{
    let id : String
    let name : String
    let email:String
    let age: Int
    let avatar: String
}
struct AlertItem: Identifiable {
    let id = UUID()
    let message: String
}
@MainActor
class RegistrationViewModel:ObservableObject{
    @Published  var email = ""
    @Published  var password = ""
    @Published  var username = ""
    @Published  var selectedPrefecture = "東京都"
    @Published var emailReset = ""
    @Published var alertMessage: String?
    @Published var alertItem: AlertItem?
    @Published var showAlert: Bool = false
    //    Login
    @Published var emailLogin = ""
    @Published var passwordLogin = ""
    @Published var emailLoginError: String? = nil
    @Published var passwordLoginError: String? = nil
    //    End Login
    //    Signup
    @Published var emailSignupError : String? = nil
    @Published var passwordSignupError:String? = nil
    @Published var usernameError : String? = nil
    //    End Signup
    @Published var currentUser:AppUserInfo?
    @Published var loginError: String?
    //Account
    @Published var accountMessage: String = ""
    @Published var showAccountMessage = false
    @Published var isLoading = false
    init(){
        self.currentUser = nil
    }
    private func mapLoginError(_ error: NSError) -> String {
        guard let code = AuthErrorCode(rawValue: error.code) else {
            return "ログインに失敗しました"
        }

        print("Firebase Error Code:", code)

        switch code {
        case .invalidCredential:
            return "メールアドレスまたはパスワードが間違っています"

        case .invalidEmail:
            return "メールアドレスの形式が正しくありません"

        case .networkError:
            return "ネットワークエラーが発生しました"

        default:
            return "ログインに失敗しました"
        }
    }
    @MainActor
    func login() async {
        self.loginError = nil
        do{
            try await AuthService.shared.login(withEmail: emailLogin, password: passwordLogin)
            loginError = nil
        }catch let error as NSError{
            showAlert = true
            loginError = mapLoginError(error)
        }
      
    }
    func showAlertForView(){
        alertItem = AlertItem(message: "登録成功 🎉")
    }
    func validateInputsLogin() -> Bool {
        var isValid = true
        
        // Validate email
        if emailLogin.isEmpty {
            emailLoginError = "メールを入力してください"
            isValid = false
        } else if !emailLogin.contains("@") {
            emailLoginError = "有効なメールアドレスを入力してください"
            isValid = false
        } else {
            emailLoginError = nil
        }
        
        // Validate password
        if passwordLogin.isEmpty {
            passwordLoginError = "パスワードを入力してください"
            isValid = false
        } else if passwordLogin.count < 6 {
            passwordLoginError = "パスワードは6文字以上必要です"
            isValid = false
        } else {
            passwordLoginError = nil
        }
        
        return isValid
    }
    func checkEmailExistsInFirestore() async -> Bool {
        let db = Firestore.firestore()

        do {
            let snapshot = try await db
                .collection("users")
                .whereField("email", isEqualTo: email)
                .limit(to: 1)
                .getDocuments()

            return !snapshot.documents.isEmpty
        } catch {
            print("❌ Check email error:", error)
            return false
        }
    }
    func validateInputSignup() async -> Bool {
        var isValid = true
        
        // Validate email
        if email.isEmpty {
            emailSignupError = "メールを入力してください"
            isValid = false
        } else if !email.contains("@") {
            emailSignupError = "有効なメールアドレスを入力してください"
            isValid = false
        } else {
            let exists = await checkEmailExistsInFirestore()
                  if exists {
                      emailSignupError = "このメールアドレスは既に登録されています"
                      isValid = false
                  } else {
                      emailSignupError = nil
                  }
        }
        
        // Validate password
        if password.isEmpty {
            passwordSignupError = "パスワードを入力してください"
            isValid = false
        } else if password.count < 6 {
            passwordSignupError = "パスワードは6文字以上必要です"
            isValid = false
        } else {
            passwordSignupError = nil
        }
        // Username
        if username.isEmpty {
            usernameError = "名前を入力してください"
            isValid = false
        } else {
            let exists = await checkUsernameExists(username: username)
            if exists {
                usernameError = "現在の名前が重複している"
                isValid = false
            } else {
                usernameError = nil
            }
        }
        return isValid
    }
    func checkUsernameExists(username: String) async -> Bool {
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("users")
                .whereField("name", isEqualTo: username)
                .limit(to: 1)
                .getDocuments()
            
            return !snapshot.documents.isEmpty
        } catch {
            print("Error checking username:", error)
            return false
        }
    }
    @MainActor
    func createUser() async {
        do {
            try await AuthService.shared.createUser(
                withEmail: email,
                password: password,
                username: username,
                selectedPrefecture: selectedPrefecture
            )
            
        } catch {
            alertMessage = error.localizedDescription
            showAlert = true
        }
    }
    func resetPassword() async {
        do {
            try await sendPasswordReset(email: emailReset)
            alertMessage = "Email reset link sent successfully."
        } catch {
            alertMessage = error.localizedDescription
        }
        showAlert = true
    }
    
    func sendPasswordReset(email: String) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            Auth.auth().sendPasswordReset(withEmail: email) { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
    func logout() {
        AuthService.shared.signOut()
    }
    
    @MainActor
    func updateAvatar(image: UIImage) async {
        do {
            let url = try await uploadAvatar(image: image)
            try await saveAvatarUrl(url)
            print("✅ Update avatar thành công")
        } catch {
            print("❌ Lỗi update avatar:", error)
        }
    }
    func uploadAvatar(image: UIImage) async throws -> String {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.badURL)
        }
        
        let ref = Storage.storage()
            .reference()
            .child("avatars/\(uid).jpg")
        
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            return "No image when changing avatar"
        }
        
        _ = try await ref.putDataAsync(data)
        let url = try await ref.downloadURL()
        
        return url.absoluteString
    }
    func saveAvatarUrl(_ url: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData([
                "avatarUrl": url
            ])
    }
    func updatePassword(
        currentPassword: String,
        newPassword: String
    ) async throws {

        guard let user = Auth.auth().currentUser,
              let email = user.email else {
            throw NSError(domain: "NoUser", code: -1)
        }

        // 1️⃣ Re-authenticate
        let credential = EmailAuthProvider.credential(
            withEmail: email,
            password: currentPassword
        )

        try await user.reauthenticate(with: credential)

        // 2️⃣ Update password
        try await user.updatePassword(to: newPassword)
    }
    func updateAgeGroup(for age: Int) -> String {
        switch age {
        case 0...9:
            return "0-9"
        case 10...19:
            return "10-19"
        case 20...29:
            return "20-29"
        case 30...39:
            return "30-39"
        case 40...49:
            return "40-49"
        case 50...59:
            return "50-59"
        default:
            return "60+"
        }
    }
    func updateProfile(
        name: String?,
        image: UIImage?,
        email:String?,
        age:String?,
        area:String?
    ) async throws {
        isLoading = true
        guard let uid = Auth.auth().currentUser?.uid else { return }

        
        var updateData: [String: Any] = [:]
        // 1️⃣ Update name nếu có
        if let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty {
            updateData["name"] = name
        }
        // 👉 Nếu có ảnh mới thì upload
        if let image = image {
             await updateAvatar(image: image)
        }
//        Email
        if let email = email, !email.trimmingCharacters(in: .whitespaces).isEmpty {
                updateData["email"] = email
            }
//        Age
        if let ageString = age, let ageInt = Int(ageString) {
                updateData["age"] = ageInt // Lưu tuổi chính xác dạng số
                
                // Tự động cập nhật nhóm tuổi (ageGroup) để đồng bộ với tính năng lọc
                // Ví dụ: 25 tuổi -> nhóm "20", 34 tuổi -> nhóm "30"
            let groupValue = updateAgeGroup(for: ageInt)
                updateData["ageGroup"] = "\(groupValue)"
            }
//        Area
        if let area = area{
            updateData["area"] = "\(area)"
        }
        // 👉 Update Firestore
        if !updateData.isEmpty{
           print(image)
            try await Firestore.firestore()
                .collection("users")
                .document(uid)
                .updateData(updateData)
        }
        accountMessage = "更新できました"
        showAccountMessage = true
        isLoading = false
       
    }
}
