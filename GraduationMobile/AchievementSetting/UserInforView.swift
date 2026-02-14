//
//  UserInforView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI

struct UserInforView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState:AppState
    @State private var canNavigate = false
    @FocusState private var isWeightFocused: Bool
    private var borderColor: Color {
        if appState.weightError != nil {
            return .red                // ❌ có lỗi
        } else if isWeightFocused {
            return Color(hex: "F16A23") // 🟧 đang nhập
        } else {
            return .gray               // bình thường
        }
    }
    var body: some View {
        NavigationStack(){
            VStack(alignment: .leading){
                Text("あなたに合ったトレーニングプランを作成するために、少し情報を教えてください！")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .padding(.bottom,20)
                Text("生年月日")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                BirthdayView()
                Text("性別")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                Picker("性別", selection: $appState.gender) {
                    Text("男性").tag("男性")
                    Text("女性").tag("女性")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                if let error = appState.genderError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                }
                Text("体重（kg）")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                TextField("",text: $appState.weight)
                    .keyboardType(.numberPad)
                    .padding()
                    .focused($isWeightFocused)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(borderColor, lineWidth: 1.5)
                    )
                    .padding(.bottom, 6)
                if let error = appState.weightError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                }
                Button {
                    if appState.validateWeight() {
                        canNavigate = true
                    }
                } label: {
                    Text("次へ")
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
                        .padding(.bottom,20)
                }
                
                NavigationLink(
                    destination: AchievementSettingView(),
                    isActive: $canNavigate
                ) {
                    EmptyView()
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
            .padding()
            .navigationBarBackButtonHidden()
            
            
        }
       
    }
}

#Preview {
    UserInforView()
}
