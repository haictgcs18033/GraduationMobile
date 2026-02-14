//
//  CommunityPageSport.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/02/07.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth
struct CommunityPageSport: View {
    @State private var selectedOption = "友達"
    let options = [ "友達", "同地域","同年代","同レベル"]
    @State private var goDetail = false
    @StateObject var vm = CommunityService()
    @StateObject var vmPresent = FriendOnlineViewModel()
    @StateObject var vmLevel = CommunityOnlineViewModel()
    @State var showSearchPopup = false
    @State var showError = false
    @State private var animateBolt = false
    var sortedUserLevelList: [UserCom] {
            vm.userComLevel.sorted { user1, user2 in
                let isRunning1 = vmLevel.activities[user1.id ?? ""] == "running"
                let isRunning2 = vmLevel.activities[user2.id ?? ""] == "running"
                
                if isRunning1 == isRunning2 { return false }
                return isRunning1 && !isRunning2
            }
        }
    var sortedUserAgeGroupList: [UserCom] {
        vm.userComAgeGroup.sorted { user1, user2 in
                let isRunning1 = vmLevel.activities[user1.id ?? ""] == "running"
                let isRunning2 = vmLevel.activities[user2.id ?? ""] == "running"
                
                if isRunning1 == isRunning2 { return false }
                return isRunning1 && !isRunning2
            }
        }
    var sortedFriendList: [UserCom] {
        vm.friendList.sorted { f1, f2 in
            let run1 = vmPresent.friendActivities[f1.id ?? ""] == "running"
            let run2 = vmPresent.friendActivities[f2.id ?? ""] == "running"
            if run1 == run2 { return false }
            return run1 && !run2
        }
    }
    var body: some View {
        NavigationStack{
            VStack{
                HeaderView()
                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        // Nút Tìm Bạn phong cách Tag
                        Button(action: { showSearchPopup = true }) {
                            HStack {
                                Image(systemName: "person.badge.plus")
                                Text("友達検索")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(hex: "F16A23"))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: Color(hex: "F16A23").opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        .sheet(isPresented: $showSearchPopup) {
                            VStack(spacing: 24) {
                                // Thanh kéo nhỏ trên cùng cho đúng chuẩn iOS
                                Capsule()
                                    .frame(width: 40, height: 4)
                                    .foregroundColor(.gray.opacity(0.3))
                                    .padding(.top, 12)

                                VStack(spacing: 8) {
                                    Text("友達を検索")
                                        .font(.system(size: 20, weight: .black))
                                    Text("名前を入力してください")
                                        .font(.system(size: 13))
                                        .foregroundColor(.gray)
                                }

                                VStack(alignment: .leading, spacing: 10) {
                                    
                                    SearchBarSport(text: $vm.searchKey)
                                    
                                   
                                    if showError || (vm.userId == "Not Found" && !vm.searchKey.isEmpty) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "exclamationmark.circle.fill")
                                            Text("ユーザーが見つかりませんでした")
                                        }
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.red)
                                        .padding(.leading, 8)
                                        .transition(.opacity)
                                    }
                                }

                                Button(action: {
                                    // Haptic feedback (Rung nhẹ khi bấm - nếu muốn)
                                    let generator = UIImpactFeedbackGenerator(style: .medium)
                                    generator.impactOccurred()
                                    
                                    vm.searchUserID(byName: vm.searchKey) { foundId in
                                        if foundId != "Not Found" {
                                            vm.friendId = foundId
                                            goDetail = true
                                            showSearchPopup = false
                                        } else {
                                            withAnimation {
                                                showError = true
                                            }
                                        }
                                    }
                                }) {
                                    HStack {
                                        Text("検索する")
                                        Image(systemName: "magnifyingglass")
                                    }
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "F16A23"), Color(hex: "FF8C42")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: Color(hex: "F16A23").opacity(0.3), radius: 10, x: 0, y: 5)
                                }
                                .disabled(vm.searchKey.isEmpty)
                                .opacity(vm.searchKey.isEmpty ? 0.5 : 1.0)

                                Spacer()
                            }
                            .padding(.horizontal, 24)
                            .presentationDetents([.height(320)]) // Tăng lên 320 để không bị chật khi hiện lỗi
                            .presentationDragIndicator(.hidden) // Ẩn cái mặc định vì mình đã vẽ Capsule riêng
                            .onAppear {
                                showError = false
                            }
                        }
                        
                        Spacer()
                        
                        // Menu chọn danh sách
                        Menu {
                            ForEach(options, id: \.self) { option in
                                Button(option) { selectedOption = option }
                            }
                        } label: {
                            HStack {
                                Text(selectedOption)
                                    .font(.system(size: 14, weight: .bold))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 10))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                        }
                    }
                    .padding(.horizontal)
                    
                    // Danh sách Scroll
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            if selectedOption == "友達" {
                                if vm.friendList.isEmpty {
                                    emptyStateView(text: "友達がまだいません")
                                } else {
                                    ForEach(sortedFriendList, id: \.self) { user in
                                        friendRow(user: user)
                                    }
                                }
                            }
                            else if selectedOption == "同年代"{
                                if vm.userComAgeGroup.isEmpty{
                                    emptyStateView(text: "ランナーが見つかりません ")
                                }else{
                                  
                                    ForEach(sortedUserAgeGroupList, id: \.self) { user in
                                        userAgeGroupView(user: user)
                                    }
                                }
                            }
                            else if selectedOption == "同レベル"{
                                if vm.userComLevel.isEmpty{
                                    emptyStateView(text: "ランナーが見つかりません ")
                                }else{
                                    ForEach(sortedUserLevelList, id: \.self) { user in
                                        userLevelRow(user: user)
                                    }
                                }
                            }
                            else {
                                if vm.userCom.isEmpty {
                                    emptyStateView(text: "ランナーが見つかりません")
                                } else {
                                    ForEach(vm.userCom, id: \.self) { user in
                                        userRow(user: user)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: vmLevel.activities)
                    }
                }
                Spacer()
            }
            .onAppear{
                vmPresent.startObserveFriends()
                goDetail = false
                Task {
                    do {
                        let db = Firestore.firestore()
                        guard let userId = Auth.auth().currentUser?.uid else{
                            return
                        }
                        let snapshot = try await db.collection("users").document(userId).getDocument()
                        
                        let data = snapshot.data()!
                        let users = try await vm.fetchUsersSameAgeAndRegion(
                            ageGroup: data["ageGroup"] as? String ?? "",
                            area: data["area"] as? String ?? "",
                            level:data["level"] as? String ?? ""
                        )
                        try await vm.fetchAllFriendsUsers()
                        // 2. QUAN TRỌNG: Truyền danh sách user vào vmLevel và bắt đầu lắng nghe
                                    // Bạn cần truyền danh sách ID mà bạn muốn theo dõi vào đây
                        let allRelevantUser = vm.userComLevel + vm.userComAgeGroup
                        vmLevel.setTargetUsers(users: allRelevantUser)
                        print(vm.userCom)
                    } catch {
                        print(error)
                    }
                }
                
            }
            .navigationDestination(isPresented: $goDetail) {
                AccountDetailPage(friendId: vm.friendId)
            }
        }
        
    }
    @ViewBuilder
    func userRow(user: UserCom) -> some View {
        HStack(spacing: 15) {
            // Avatar: Dành cho người lạ, chúng ta không dùng viền trạng thái quá nổi bật
            avatarImage(url: user.avatarUrl)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(.black)
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 10))
                    Text(user.area)
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Nút "Xem hồ sơ" thiết kế kiểu Tag màu cam nhạt
            HStack(spacing: 4) {
                Text("ビュー") // View
                    .font(.system(size: 12, weight: .bold))
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(hex: "F16A23").opacity(0.1))
            .foregroundColor(Color(hex: "F16A23"))
            .cornerRadius(10)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(16)
        // Đổ bóng nhẹ hơn friendRow một chút để phân cấp
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 3)
        .onTapGesture {
            vm.friendId = user.id ?? ""
            goDetail = true
        }
    }
    @ViewBuilder
    func friendRow(user: UserCom) -> some View {
        let uid = user.id ?? ""
        let isRunning = vmPresent.friendActivities[uid] == "running"
        
        HStack(spacing: 15) {
            // Avatar với viền trạng thái
            ZStack(alignment: .bottomTrailing) {
                avatarImage(url: user.avatarUrl)
                
                // Chấm xanh nếu đang online/running
                Circle()
                    .fill(isRunning ? Color(hex: "06FC50") : Color.gray)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.system(size: 16, weight: .black))
                
                if isRunning {
                    HStack(spacing: 4) {
                        Image(systemName: "figure.run")
                            .font(.system(size: 10))
                        Text("アクティブ中")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "06FC50"))
                } else {
                    Text("オフライン")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            // --- ACTION/STATUS ICON (iOS 16 Compatible) ---
            if isRunning {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                    .font(.system(size: 14))
                    .scaleEffect(animateBolt ? 1.2 : 1.0)
                    .onAppear { animateBolt = true }
                    // Sử dụng animation cũ thay cho symbolEffect
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: animateBolt)
            }
            HStack(spacing: 4) {
                Text("ビュー") // View
                    .font(.system(size: 12, weight: .bold))
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(hex: "F16A23").opacity(0.1))
            .foregroundColor(Color(hex: "F16A23"))
            .cornerRadius(10)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: isRunning ? Color(hex: "06FC50").opacity(0.12) : Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .onTapGesture {
            vm.friendId = user.id ?? ""
            goDetail = true
        }
    }
    func getLevelColor(level: String) -> Color {
        switch level {
        case "初心者":
            return Color.blue // Hoặc màu xanh bạn đang dùng
        case "中級":
            return Color.orange // Màu cam cho trung cấp
        case "上級":
            return Color.red // Màu đỏ cho cao cấp
        default:
            return Color.gray
        }
    }
    @ViewBuilder
    func userAgeGroupView(user: UserCom) -> some View {
        let uid = user.id ?? ""
        let isOnline = vmLevel.activeUserIds.contains(uid)
        let isRunning = vmLevel.activities[uid] == "running"
        let levelColor = getLevelColor(level: user.level)
        return HStack(spacing: 15) {
            // --- AVATAR ---
            ZStack(alignment: .bottomTrailing) {
                avatarImage(url: user.avatarUrl)
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                
                StatusDot(isActive: isRunning)
            }
            
            // --- THÔNG TIN USER ---
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(user.name)
                        .font(.system(size: 16, weight: .black))
                }
                if isRunning {
                    HStack(spacing: 4) {
                    
                        Image(systemName: "figure.run")
                            .font(.system(size: 10))
                        Text("トレーニング中")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "06FC50"))
                } else {
                    HStack(spacing: 5) {
                        Text("\(user.ageGroup)代")
                            .font(.system(size: 12, weight: .medium))
                        Text("•")
                        Text("オフライン")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // --- ACTION/STATUS ICON (iOS 16 Compatible) ---
            if isRunning {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                    .font(.system(size: 14))
                    .scaleEffect(animateBolt ? 1.2 : 1.0)
                    .onAppear { animateBolt = true }
                    // Sử dụng animation cũ thay cho symbolEffect
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: animateBolt)
            }
            
            HStack(spacing: 4) {
                Text("ビュー") // View
                    .font(.system(size: 12, weight: .bold))
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(hex: "F16A23").opacity(0.1))
            .foregroundColor(Color(hex: "F16A23"))
            .cornerRadius(10)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: isRunning ? Color(hex: "06FC50").opacity(0.12) : Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .onTapGesture {
            vm.friendId = uid
            goDetail = true
        }
    }
    @ViewBuilder
    func userLevelRow(user:UserCom) -> some View{
        let uid = user.id ?? ""
        let isOnline = vmLevel.activeUserIds.contains(uid)
        let isRunning = vmLevel.activities[uid] == "running"
        let levelColor = getLevelColor(level: user.level)
        return HStack(spacing: 15) {
            // --- AVATAR ---
            ZStack(alignment: .bottomTrailing) {
                avatarImage(url: user.avatarUrl)
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                
                StatusDot(isActive: isRunning)
            }
            
            // --- THÔNG TIN USER ---
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(user.name)
                        .font(.system(size: 16, weight: .black))
                }
                
                if isRunning {
                    HStack(spacing: 4) {
                    
                        Image(systemName: "figure.run")
                            .font(.system(size: 10))
                        Text("トレーニング中")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "06FC50"))
                } else {
                    HStack(spacing: 5) {
                        Text(user.level)
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(isRunning ? Color(hex: "06FC50").opacity(0.1) : levelColor.opacity(0.1))
                            .foregroundColor(isRunning ? Color(hex: "06FC50") : levelColor)
                            .cornerRadius(4)
                        Text("オフライン")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // --- ACTION/STATUS ICON (iOS 16 Compatible) ---
            if isRunning {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                    .font(.system(size: 14))
                    .scaleEffect(animateBolt ? 1.2 : 1.0)
                    .onAppear { animateBolt = true }
                    // Sử dụng animation cũ thay cho symbolEffect
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: animateBolt)
            }
            
            HStack(spacing: 4) {
                Text("ビュー") // View
                    .font(.system(size: 12, weight: .bold))
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(hex: "F16A23").opacity(0.1))
            .foregroundColor(Color(hex: "F16A23"))
            .cornerRadius(10)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: isRunning ? Color(hex: "06FC50").opacity(0.12) : Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .onTapGesture {
            vm.friendId = uid
            goDetail = true
        }
    }
    // Hàm hỗ trợ hiển thị Avatar tránh lặp code
    func avatarImage(url: String) -> some View {
        AsyncImage(url: URL(string: url)) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
//                Image("logo")
//                    .resizable().scaledToFill()
                ProgressView()
            }
        }
        .frame(width: 55, height: 55)
        .clipShape(Circle())
        .background(Circle().fill(Color.gray.opacity(0.1)))
    }
    @ViewBuilder
    private func emptyStateView(text: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "person.3.sequence.fill")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.3))
                .padding(.top, 40)
            
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}
struct StatusDot: View {
    let isActive: Bool
  
    @State private var animate = false

    var body: some View {
        ZStack {
            if isActive {
                // Hiệu ứng vòng tròn tỏa ra (Ripple effect) khi đang chạy
                Circle()
                    .stroke(Color(hex: "06FC50"))
                    .frame(width: 14, height: 14)
                    .scaleEffect(animate ? 2.2 : 1)
                    .opacity(animate ? 0 : 0.8)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false), value: animate)
            }
            
            // Chấm tròn chính
            Circle()
                .fill(isActive ? Color(hex: "06FC50") : Color.gray)
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
        }
        .onAppear {
            // Kích hoạt hiệu ứng ngay khi xuất hiện
            animate = true
        }
    }
}
struct SearchBarSport: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool // Thêm để bắt trạng thái focus

    var body: some View {
        HStack(spacing: 12) {
            // Icon kính lúp với màu nhấn
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(isFocused ? Color(hex: "F16A23") : .gray)
            
            TextField("友達の名前を入力...", text: $text)
                .font(.system(size: 15, weight: .medium))
                .textFieldStyle(.plain)
                .focused($isFocused) // Gắn focus state
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.6))
                        .font(.system(size: 18))
                }
                .transition(.opacity.combined(with: .scale)) // Hiệu ứng xuất hiện mượt
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52) // Tăng độ cao một chút cho cảm giác thoáng
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isFocused ? Color.white : Color(.systemGray6).opacity(0.8))
        )
        .overlay(
            // Viền mỏng màu cam xuất hiện khi nhấn vào
            RoundedRectangle(cornerRadius: 16)
                .stroke(isFocused ? Color(hex: "F16A23").opacity(0.5) : Color.clear, lineWidth: 1.5)
        )
        .shadow(color: isFocused ? Color(hex: "F16A23").opacity(0.1) : Color.clear, radius: 10, x: 0, y: 5)
        .animation(.easeInOut(duration: 0.2), value: isFocused) // Hiệu ứng chuyển cảnh
    }
}

#Preview {
    CommunityPageSport()
}
