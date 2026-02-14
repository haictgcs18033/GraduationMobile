//
//  AccountDetailPage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/25.
//

import SwiftUI
struct AccountDetailPage: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = FriendViewModel()
 
    @State var showUnfriendDialog = false
    let friendId: String?

    var body: some View {
        ScrollView { // Dùng ScrollView để không bị tràn màn hình trên máy nhỏ
            VStack(spacing: 25) {
                
                // MARK: - Header Section
                VStack(spacing: 15) {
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
                        
                        avatarImage(url: vm.friendInfo?.avatar ?? "")
                            .frame(width: 140, height: 140)
                            .shadow(radius: 10)
                    }
                    
                    VStack(spacing: 5) {
                        Text(vm.friendInfo?.name ?? "Runner")
                            .font(.system(size: 28, weight: .black))
                        
                        Text(vm.friendInfo?.email ?? "")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 20)

                // MARK: - Action Button
                statusButton
                    .padding(.horizontal, 20)

                // MARK: - Achievements Section (Thành tích)
                VStack(alignment: .leading, spacing: 15) {
                    Text("情報 ")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        if let user = vm.additionalInfo{
                            achievementRow(
                                    icon: "person.2.fill",
                                    color: .green,
                                    title: "友達",
                                    value: "\(vm.friendList.count)人"
                                )
                            achievementRow(
                                    icon: "flame.fill",
                                    color: .red,
                                    title: "最長ランニングストリーク",
                                    value: "\(user.maxStreak)日間" // Streak thường dùng "Ngày" hoặc "Lần" sẽ hợp lý hơn
                                )
                            achievementRow(
                                icon: "person.fill",
                                color: .blue,
                                title: "個人チャレンジ",
                                value: "\(user.individual)個達成"
                            )
                            achievementRow(
                                icon: "figure.run.square.stack.fill",
                                color: .orange,
                                title: "コミュニティチャレンジ",
                                value: "\(user.community)個達成"
                            )
                           
                            achievementRow(
                                icon: "mappin.and.ellipse",
                                color: .purple,
                                title: "エリア",
                                value: "\(user.area)"
                            )

                       
                            achievementRow(
                                icon: "chart.line.uptrend.xyaxis.circle.fill",
                                color: .cyan,
                                title: "レベル",
                                value: "\(user.level)"
                            )

                            
                            achievementRow(
                                icon: "person.2.square.stack.fill",
                                color: .pink,
                                title: "年代",
                                value: "\(user.ageGroup)"
                            )
                        }
                       
                        
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("戻る")
                    }
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .bold))
                }
            }
        }
        .onAppear {
            Task {
                try await vm.fetchUser(userId: friendId ?? "")
                try await vm.fetchFriendInfo(userId: friendId ?? "")
                try await vm.fetchFriendList(from: friendId ?? "")
                try await vm.listenFriendStatus(friendId: friendId ?? "")
            }
        }
    }

    // MARK: - Subviews
    
    @ViewBuilder
    private var statusButton: some View {
        switch vm.friendStatus {
        case .none:
            actionButton(title: "フォローする", color: Color(hex: "F16A23"), icon: "person.badge.plus") {
                vm.sendFriendRequest(to: friendId ?? "")
            }
        case .pending:
            actionButton(title: "申請中...", color: .gray.opacity(0.5), icon: "timer", isDisabled: true) {}
        case .requested:
            actionButton(title: "リクエストを承認", color: Color(hex: "F16A23"), icon: "checkmark.circle.fill") {
                vm.acceptFriendRequest(from: friendId ?? "")
            }
        case .accepted:
            actionButton(title: "友達を解除", color: .green, icon: "person.fill.checkmark") {
                showUnfriendDialog = true
            }
            .confirmationDialog("友達を解除しますか？", isPresented: $showUnfriendDialog) {
                Button("解除する", role: .destructive) { vm.unfriend(friendId: friendId ?? "") }
                Button("キャンセル", role: .cancel) {}
            }
        case .none:
            EmptyView()
        }
    }

    func actionButton(title: String, color: Color, icon: String, isDisabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(color)
            .cornerRadius(15)
        }
        .disabled(isDisabled)
    }

    func achievementRow(icon: String, color: Color, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.black.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .black))
        }
    }
    
    // Hàm tái sử dụng từ các view trước
    private func avatarImage(url: String) -> some View {
        AsyncImage(url: URL(string: url)) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
//                Image("logo").resizable().scaledToFill()
                ProgressView()
            }
        }
        .clipShape(Circle())
    }
}
//struct AccountDetailPage: View {
//    @Environment(\.dismiss) var dismiss
//    @StateObject private var vm = FriendViewModel()
//    @StateObject var vmFriend = CommunityService()
//   
//    @State var showUnfriendDialog = false
//    let friendId: String?
//    var body: some View {
//        VStack{
//            VStack{
//                if let user = vm.friendInfo,
//                    let url = URL(string: user.avatar) {
//                 
//                 AsyncImage(url: url) { phase in
//                     switch phase {
//                     case .empty:
//                         ProgressView()
//                     case .success(let image):
//                         image
//                             .resizable()
//                             .scaledToFill()
//                             .frame(width: 150, height: 150)
//                             .clipShape(Circle())
//                             .padding(.bottom, 50)
//                     case .failure(_):
//                         Image("logo")
//                             .resizable()
//                             .scaledToFill()
//                             .frame(width: 150, height: 150)
//                             .clipShape(Circle())
//                             .padding(.bottom, 50)
//                     @unknown default:
//                         Image("logo")
//                             .resizable()
//                             .scaledToFill()
//                             .frame(width: 150, height: 150)
//                             .clipShape(Circle())
//                             .padding(.bottom, 50)
//                     }
//                 }
//                 
//             } else {
//                 Image("logo")
//                     .resizable()
//                     .scaledToFill()
//                     .frame(width: 150, height: 150)
//                     .clipShape(Circle())
//                     .padding(.bottom, 50)
//             }
//                if let user = vm.friendInfo{
//                    Text("\(user.name)")
//                        .font(.system(size: 32))
//                        .fontWeight(.bold)
//                        .padding()
//                    Text("\(user.email)")
//                        .font(.system(size: 32))
//                        .fontWeight(.bold)
//                }
//                Group {
//                    switch vm.friendStatus {
//
//                    case .none:
//                        Button {
//                            vm.sendFriendRequest(to: friendId ?? "")
//                        } label: {
//                            Text("フォローする")
//                                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
//                                .background(Color(hex:"F16A23"))
//                                .foregroundColor(Color.white)
//                                .fontWeight(.bold)
//                                .cornerRadius(10)
//                                .padding(.bottom,20)
//                        }
//
//                    case .pending:
//                        Text("申請中")
//                            .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
//                            .background(Color.gray.opacity(0.3))
//                            .foregroundColor(Color.gray)
//                            .fontWeight(.bold)
//                            .cornerRadius(10)
//                            .padding(.bottom,20)
//
//                    case .requested:
//                        Button{
//                            vm.acceptFriendRequest(from:  friendId ?? "")
//                        }label:{
//                            Text("リクエストを承認")
//                                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
//                                .background(Color(hex:"F16A23"))
//                                .foregroundColor(Color.white)
//                                .fontWeight(.bold)
//                                .cornerRadius(10)
//                                .padding(.bottom,20)
//                        }
//                       
//
//                    case .accepted:
//                        Button{
//                            showUnfriendDialog = true
//                        } label:{
//                            Text("友だち")
//                                .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
//                                .background(Color.green)
//                                .foregroundColor(.white)
//                                .fontWeight(.bold)
//                                .cornerRadius(10)
//                                .padding(.bottom,20)
//                        }
//                        .confirmationDialog(
//                            "友だちを解除しますか？",
//                            isPresented: $showUnfriendDialog
//                        ) {
//                            Button("解除する", role: .destructive) {
//                                showUnfriendDialog = false
//                                vm.unfriend(friendId: friendId ?? "")
//                            }
//                            Button("キャンセル", role: .cancel) {
//                                showUnfriendDialog = false
//                            }
//                        }
//                        
//                       
//                    }
//                }
//
//            }
//            VStack(alignment: .leading){
//                Text("成績")
//                Text("ハート2400個獲得")
//                Text("個人チャレンジ30個達成")
//                Text("コミュニテイチャレンジ30個達成")
//            }
//            VStack(alignment: .leading){
//                Text("成績")
//                Text("ハート2400個獲得")
//                Text("個人チャレンジ30個達成")
//                Text("コミュニテイチャレンジ30個達成")
//            }
//        }
//        .navigationBarBackButtonHidden(true)
//        .toolbar {
//            ToolbarItem(placement: .navigationBarLeading) {
//                Button(action: {
//                   dismiss()
//                }) {
//                    HStack {
//                        Image(systemName: "chevron.left")   // Icon tuỳ chỉnh
//                        Text("戻る")                         // Text tuỳ chỉnh
//                    }
//                }
//            }
//        }
//        .onAppear{
//            Task{
//                try await vm.fetchUser(userId: friendId ?? "")
//                try await vm.listenFriendStatus(friendId: friendId ?? "")
//            }
//            print("Checking\(vm.friendStatus ?? .none)")
//        }
//        .onDisappear {
//            dismiss()
//        }
//       
//    }
//}



