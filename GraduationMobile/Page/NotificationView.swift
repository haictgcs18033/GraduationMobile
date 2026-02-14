//
//  NotìicationView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/19.
//

import SwiftUI
import FirebaseAuth
struct NotificationView: View {
    @StateObject private var vm = NotificationViewModel()
    @State private var isProcessing = false
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // MARK: - Custom Navigation Bar
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("通知")
                            .font(.system(size: 34, weight: .black)) // Size 34 là chuẩn Large Title
                            .foregroundColor(.black)
                        
                        if !vm.notifications.isEmpty {
                            Text("\(vm.notifications.count) 件の新着")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(hex: "F16A23"))
                        }
                    }
                    
                    Spacer()
                    
                    // Nút xóa tất cả kiểu Text Button tinh tế
                    if !vm.notifications.isEmpty {
                        Button(action: {
                            Task {
                                guard let userId = Auth.auth().currentUser?.uid else { return }
                                try await vm.clearNotifications(userId: userId)
                            }
                        }) {
                            Text("すべて削除")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)

                // MARK: - Content Section
                if vm.notifications.isEmpty {
                    Spacer()
                    emptyView // Nhớ sử dụng hàm emptyView bạn đã định nghĩa
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(vm.notifications) { notif in
                                NotificationRow(notification: notif, vm: vm)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .background(Color(.systemGray6).opacity(0.5).ignoresSafeArea())
//            .navigationTitle("通知")
            .onAppear {
                vm.listenNotificationsRealtimeSheet()
                Task {
                    try await vm.markAllAsRead()
                    try await vm.fetchAllNotifications()
                }
            }
            
            .onDisappear {
                vm.stopListening()
            }
        }
    }
}
struct NotificationRow: View {
    let notification: UserNotification
    @ObservedObject var vm: NotificationViewModel
    @StateObject var vmFriend = FriendViewModel()
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar Section
            avatarSection
            
            VStack(alignment: .leading, spacing: 6) {
                // Header: Tên người gửi + Nội dung
                let senderName = vm.friendInfoDict[notification.fromUserId]?.name ?? "誰か"
                
                (Text(senderName).font(.system(size: 15, weight: .bold)) +
                 Text(" から友だちリクエストが届きました")
                    .font(.system(size: 14))
                    .foregroundColor(.black.opacity(0.8)))
                
                // Thời gian
                Text(notification.createdAt, style: .time)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                // Action Buttons hoặc Status Badge
                if vm.isFriendMap[notification.id ?? ""] == false {
                    HStack(spacing: 10) {
                        // Nút Chấp nhận
                        Button(action: {
                            vm.acceptFriendRequest(from: notification.fromUserId, notificationId: notification.id ?? "")
                        }) {
                            Text("承認")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(Color(hex: "F16A23")) // Màu cam thương hiệu
                                .cornerRadius(10)
                        }
                        
                        // Nút Từ chối
                        Button(action: {
                            vm.rejectFriendRequest(from: notification.fromUserId, notificationId: notification.id ?? "")
                        }) {
                            Text("拒否")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.top, 4)
                } else {
                    // Trạng thái đã là bạn bè
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill.checkmark")
                        Text("友達になりました")
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
        .onAppear {
            Task {
                try? await vm.getfriend(friendId: notification.fromUserId)
                try? await vm.loadFriendStatus(notification: notification)
                try? await vmFriend.fetchUser(userId: notification.fromUserId)
            }
        }
    }
    
    // MARK: - Avatar ViewBuilder cho gọn code
    @ViewBuilder
    private var avatarSection: some View {
        AsyncImage(url: URL(string: vmFriend.friendInfo?.avatar ?? "")) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            default:
//                Image("logo").resizable().scaledToFill()
                ProgressView()
            }
        }
        .frame(width: 55, height: 55)
        .background(Color.gray.opacity(0.1))
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.gray.opacity(0.1), lineWidth: 1))
    }
}
var emptyView: some View {
    VStack(spacing: 12) {
        Image(systemName: "bell.slash")
            .font(.system(size: 50))
            .foregroundColor(.gray)
        
        Text("通知はありません")
            .font(.headline)
            .foregroundColor(.gray)
        
        Text("新しい通知はこちらに表示されます")
            .font(.subheadline)
            .foregroundColor(.secondary)
    }
    .padding()
}

