//
//  LoginView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/12.
//

import SwiftUI

enum Field {
    case email, password
}
struct LoginView: View {
//    @StateObject var vm = RegistrationViewModel()
    @EnvironmentObject var vm: RegistrationViewModel
    @FocusState private var focusedField: Field?

    
    var body: some View {
        NavigationStack{
            VStack(spacing: 28) {

                logoSection

                // 🧾 FORM CARD
                
                formSection
                // 🔥 LOGIN BUTTON
                Button {
                    if vm.validateInputsLogin() {
                        Task {
                            await vm.login()
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("ログイン")
                    }
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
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
                    .cornerRadius(16)
                    .shadow(color: Color(hex: "F16A23").opacity(0.35),
                            radius: 10, y: 6)
                }

                // 🆕 SIGNUP
                NavigationLink(destination: SignupView()) {
                    Text("新規登録")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "23B7F1"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "23B7F1"), lineWidth: 2)
                        )
                }
            }
            .padding(.horizontal)
            .padding(.top, 40)
           
            .alert("\(vm.loginError ?? "")", isPresented: $vm.showAlert) {
               
                Button("OK", role: .cancel) {
                    vm.showAlert = false
                }
            }
            .onAppear{
                print(vm.loginError)
            }
          
            
        }
        
        
    }
}
private extension LoginView{
    var emailBorderStyle: AnyShapeStyle {
        if vm.emailLoginError != nil {
            return AnyShapeStyle(Color.red)
        }

        if focusedField == .email {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color(hex: "F16A23"), Color(hex: "F16A23")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }

        return AnyShapeStyle(Color.gray.opacity(0.3))
    }
    var passwordBorderStyle: AnyShapeStyle {
        if vm.passwordLoginError != nil {
            return AnyShapeStyle(Color.red)
        }

        if focusedField == .password {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color(hex: "F16A23"), Color(hex: "FF8A3D")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }

        return AnyShapeStyle(Color.gray.opacity(0.3))
    }
    var logoSection: some View{
        // 🧑 LOGO – HERO
        ZStack {
            // Shadow nền nhẹ
            Image("logo")
                .resizable()
                .scaledToFill()
                .frame(width: 130, height: 130)
                .clipShape(Circle())
        }
        .overlay(
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(hex: "F16A23"),
                            Color(hex: "23B7F1")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .padding(.bottom, 10)
    }
    var formSection: some View {
        VStack(spacing: 20) {

            // 📧 EMAIL
            VStack(alignment: .leading, spacing: 6) {
                TextField("メール", text: $vm.emailLogin)
                    .padding()
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(emailBorderStyle, lineWidth: 2)
                    )
                    .focused($focusedField, equals: .email)
                    .shadow(
                        color: focusedField == .email
                            ? Color(hex: "F16A23").opacity(0.25)
                            : .black.opacity(0.08),
                        radius: 8
                    )

                if let error = vm.emailLoginError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.leading, 4)
                }
            }
           

            // 🔒 PASSWORD
            VStack(alignment: .leading, spacing: 6) {
                SecureField("パスワード", text: $vm.passwordLogin)
                    .padding()
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(passwordBorderStyle, lineWidth: 2)
                    )
                    .focused($focusedField, equals: .password)
                    .shadow(
                        color: focusedField == .password
                            ? Color(hex: "F16A23").opacity(0.25)
                            : .black.opacity(0.08),
                        radius: 8
                    )

                if let error = vm.passwordLoginError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.leading, 4)
                }
            }
            HStack{
                Spacer()
                NavigationLink(destination:ResetPasswordView()){
                    Text("パスワードリセット")
                        .foregroundColor(Color(hex:"F16A23"))
                        .fontWeight(.bold)
                        .cornerRadius(10)
                        
                }
            }
        }
       
    }

}
#Preview {
    LoginView()
}
