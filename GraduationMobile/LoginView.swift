//
//  LoginView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/12.
//

import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    var body: some View {
        NavigationStack{
            VStack{
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150,height: 150)
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(Color.blue, lineWidth: 4) // 枠線
                    )
                    .padding(.bottom,50)
                TextField("メール",text: $email)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.horizontal,16)
                    .padding(.bottom,20)
                TextField("パスワード",text: $password)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.horizontal,16)
                    .padding(.bottom,20)
                Button(action:{
                    
                }){
                    Text("ログイン")
                }
                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                .background(Color(hex:"F16A23"))
                .foregroundColor(Color.white)
                .fontWeight(.bold)
                .cornerRadius(10)
                .padding(.bottom,20)
               
                NavigationLink(destination: SignupView()) {
                    Text("登録")
                        .frame(width: UIScreen.main.bounds.width - 30, height: 50)
                        .background(Color(hex: "23B7F1"))
                        .foregroundColor(.white)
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
