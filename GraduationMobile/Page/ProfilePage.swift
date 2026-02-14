//
//  ProfilePage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import SwiftUI
import Firebase
import FirebaseAuth
struct ProfilePage: View {
    @StateObject var vm = RegistrationViewModel()
    @StateObject var vmLevel = ChallengeViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(spacing: 28) {

                    // 🧑 AVATAR – HERO
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "2FB7FF")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 170, height: 170)
                            .shadow(color: Color(hex: "F16A23").opacity(0.4),
                                    radius: 20)

                        if let user = appState.currentUserTakeImage,
                           let url = URL(string: user.avatar) {

                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                default:
                                    ProgressView()
    //                                Image("logo")
    //                                    .resizable()
    //                                    .scaledToFill()
                                }
                            }
                            .frame(width: 150, height: 150)
                            .clipShape(Circle())
                        }
                    }

                    // 👤 USER INFO
                    if let user = appState.currentUserTakeImage {
                        VStack(spacing: 6) {
                            Text(user.name)
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(Color(hex: "0A2A43"))

                            Text(user.email)
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                    }
                    HStack(spacing: 15) {
                        // Thanh trang trí phong cách Sporty
                        Rectangle()
                            .fill(Color(hex: "F16A23"))
                            .frame(width: 4, height: 35)
                            .cornerRadius(2)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("現在のレベル")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                                .italic() // Tạo cảm giác tốc độ
                            
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text("レベル")
                                    .font(.system(size: 14, weight: .black))
                                    .italic()
                                
                                // Text hiển thị Level thực tế
                                Text("\(vmLevel.userLevel ?? "初心者")")
                                    .font(.system(size: 22, weight: .black))
                                    .italic()
                                    .foregroundColor(Color(hex: "F16A23"))
                            }
                        }

                        Spacer()

                        // Nút điều hướng phong cách nút bấm thể thao
                        NavigationLink(destination: ChangeLevelPage()) {
                            HStack {
                                Text("変更")
                                    .font(.system(size: 13, weight: .black))
                                    .italic()
                                Image(systemName: "chevron.right.circle.fill")
                                    .font(.system(size: 18))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                ZStack {
                                    Color.black
                                    // Hiệu ứng vát chéo nhẹ cho nút (optional)
                                    LinearGradient(colors: [.white.opacity(0.2), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                                }
                            )
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 3)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
                    )
                    .padding(.horizontal)
                    // 🧩 ACTION GRID
                    VStack(spacing: 20) {

                        HStack(spacing: 20) {

                            NavigationLink(destination: AccountPage()) {
                                SportCard(
                                    icon: "person.fill",
                                    title: "アカウント",
                                    gradient: [Color(hex: "2FB7FF"), Color(hex: "0A2A43")]
                                )
                            }

                            NavigationLink(destination: PasswordPage()) {
                                SportCard(
                                    icon: "lock.fill",
                                    title: "パスワード",
                                    gradient: [Color(hex: "F16A23"), Color(hex: "FF8A3D")]
                                )
                            }
                        }
                            
                        // 🔥 LOGOUT BUTTON
                        Button {
                            vm.logout()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 20, weight: .bold))

                                Text("ログアウト")
                                    .font(.system(size: 17, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.red,
                                        Color(hex: "F16A23")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: Color.red.opacity(0.35),
                                    radius: 10, y: 6)
                        }
                        .padding(.top, 30)

                       
                        
                    }
                }
                .padding(.top, 40)
                .padding(.horizontal)
               

                .onAppear{
                    guard let userId = Auth.auth().currentUser?.uid else{
                        return
                    }
                    Task{
                        try await appState.fetchUser(userId: userId)
                        try await vmLevel.fetchUserLevel()
                    }
                }
            }
            
            
        }
      
       
    }
}
struct SportCard: View {
    let icon: String
    let title: String
    let gradient: [Color]

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundColor(.white)

            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(width: 150, height: 150)
        .background(
            LinearGradient(
                colors: gradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: gradient.first!.opacity(0.4),
                radius: 10, y: 6)
    }
}



//#Preview {
//    ProfilePage()
//}
