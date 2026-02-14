//
//  PasswordPage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/20.
//

import SwiftUI
import FirebaseAuth
struct PasswordPage: View {
    @State private var oldPassword = ""
    @State private var oldPasswordError:String?
    @State private var password = ""
    @State private var passwordError:String?
    @State private var passwordCheck = ""
    @State private var passwordCheckError:String?
    @Environment(\.dismiss) var dismiss
    @StateObject var vm = RegistrationViewModel()
    @State var showAlert = false
    @State var alertMessage = ""
    func validateInputsLogin() -> Bool {
        var isValid = true
        // Validate password
        if oldPassword.count < 6 {
            oldPasswordError = "パスワードは6文字以上必要です"
            isValid = false
        } else {
            oldPasswordError = nil
        }
        if passwordCheck.count < 6 {
            passwordCheckError = "パスワードは6文字以上必要です"
            isValid = false
        }else if password != passwordCheck {
            passwordCheckError = "パスワードが一致しません"
            isValid = false
        }
        else {
            passwordCheckError = nil
        }
        
        return isValid
    }
    func firebaseAuthErrorToJapanese(_ error: Error) -> String {
        guard let errCode = AuthErrorCode(rawValue: (error as NSError).code) else {
            return "不明なエラーが発生しました"
        }

        switch errCode {
        case .invalidCredential:
            return "現在のパスワードが正しくありません"
        default:
            return "エラーが発生しました（\(errCode.rawValue)）"
        }
    }
    var body: some View {
        VStack{
            VStack(alignment:.leading){
                Text("現在のパスワード")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "F16A23"))
                SecureField("",text: $oldPassword)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.bottom,20)
                if let error = oldPasswordError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                }
                Text("パスワード")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "F16A23"))
                SecureField("",text: $password)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.bottom,20)
                if let error = passwordError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                }
                Text("パスワード確認")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "F16A23"))
                SecureField("",text: $passwordCheck)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.bottom,20)
                if let error = passwordCheckError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                }
              
            }
            Button(action:{
                // try await vm.updateAvatar(image: uiImage)
                if validateInputsLogin(){
                    Task{
                        do {
                              try await vm.updatePassword(
                                  currentPassword: oldPassword,
                                  newPassword: password
                              )
                              alertMessage = "パスワードを更新しました"
                          } catch {
                              alertMessage = firebaseAuthErrorToJapanese(error)
                          }
                          showAlert = true
                    }
                   
                }
                
            }){
                Text("更新")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .font(.system(size: 17, weight: .bold))
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "F16A23"),
                                Color(hex: "FF8A3D")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(14)
                    .shadow(
                        color: Color(hex: "F16A23").opacity(0.35),
                        radius: 10,
                        y: 5
                    )
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")   // Icon tuỳ chỉnh
                        Text("戻る")                         // Text tuỳ chỉnh
                    }
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .bold))
                }
            }
        }
        
        .padding()
        .alert("\(alertMessage ?? "")", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
               showAlert = false
            }
        }
       
        
    }
}

#Preview {
    PasswordPage()
}
