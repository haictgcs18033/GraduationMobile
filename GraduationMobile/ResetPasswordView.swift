//
//  ResetPasswordView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/28.
//

import SwiftUI

struct ResetPasswordView: View {
    @StateObject var viewModel = RegistrationViewModel()
    @Environment(\.dismiss) var dismiss
    @FocusState private var isEmailFocused: Bool
    var body: some View {
        VStack{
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
            .padding(.bottom, 50)
            TextField("メール",text: $viewModel.emailReset)
                .padding()
                 .focused($isEmailFocused)
                 .overlay(
                     RoundedRectangle(cornerRadius: 8)
                        .stroke(isEmailFocused ?  AnyShapeStyle( LinearGradient(
                            colors: [Color(hex: "F16A23"), Color(hex: "F16A23")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )) : AnyShapeStyle( Color.gray.opacity(0.3)), lineWidth: 1)
                 )
                 .shadow(
                    color: isEmailFocused
                     ? Color.orange.opacity(0.25)
                     : .black.opacity(0.05),
                     radius: isEmailFocused ? 8 : 4
                 )
                 .animation(.easeInOut(duration: 0.2), value: isEmailFocused)
                 .padding(.horizontal, 16)
                 .padding(.bottom, 20)
            
            Button(action:{
                Task{
                    await viewModel.resetPassword()
                }
            }){
                Text("送信")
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
            
            Button(action:{
                dismiss()
            }){
                Text("戻る")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.white)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "23B7F1"),
                                Color(hex: "2FB7FF")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(
                        color: Color(hex: "23B7F1").opacity(0.35),
                        radius: 8,
                        y: 4
                    )
            }
            
            
        }
        .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) { }
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    ResetPasswordView()
}
