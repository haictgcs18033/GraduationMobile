//
//  SignupView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/12.
//

import SwiftUI

struct SignupView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    @State private var selectedOption = "東京都"
    let options = ["東京都", "北海道 ", "青森県"]
    @Environment(\.dismiss) var dismiss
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
                
                TextField("名前",text: $name)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.horizontal,16)
                    .padding(.bottom,20)
                Menu {
                    ForEach(options, id: \.self) { option in
                        Button(option) {
                            selectedOption = option
                        }
                    }
                } label: {
                   
                    HStack {
                        Text(selectedOption)
                        Spacer()
                        Image(systemName: "arrow.down.circle.fill")
                           
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .foregroundColor(Color.black)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8).stroke(Color.gray,lineWidth: 1)
                    }
                }
                .padding(.horizontal,16)
                .padding(.bottom,20)
                Button(action:{
                    
                }){
                    Text("登録")
                }
                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                .background(Color(hex:"F16A23"))
                .foregroundColor(Color.white)
                .fontWeight(.bold)
                .cornerRadius(10)
                .padding(.bottom,20)
                Button(action:{
                    dismiss()
                }){
                    Text("戻る")
                }
                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                .background(Color(hex:"23B7F1"))
                .foregroundColor(Color.white)
                .fontWeight(.bold)
                .cornerRadius(10)
                
            }
            .navigationBarBackButtonHidden()
        }
       
    }
}

#Preview {
    SignupView()
}
