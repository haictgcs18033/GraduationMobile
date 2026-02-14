//
//  ChallengePage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import SwiftUI
import Firebase
import FirebaseAuth
// Enum để định nghĩa các Tab và giá trị của chúng
enum TabChallenge: String {
    case individual = "個人"
    case community = "コミュニティ"
}
struct ChallengeCardView: View {
    let currentStep:Int
    let task: ChallengeTask
    let isEasyRunning: Bool
    let onStart: () -> Void
    let onStop: () -> Void
    @StateObject var vm = ChallengeViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        ZStack{
            VStack(alignment: .leading, spacing: 14) {
                
                HStack {
                    Text(task.difficulty.rawValue)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .cornerRadius(8)
                    Spacer()
                    if vm.challengeEasy == task.targetSteps{
                        Text("達成")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex:"06FC50"))
                    }
                    
                }
                // 🎯 TARGET
                VStack(alignment: .leading, spacing: 6) {
                    Text("目標歩数")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(vm.challengeEasy) / \(task.targetSteps)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                // 🚶 CURRENT STEPS
                HStack {
                    Image(systemName: "figure.walk")
                        .foregroundColor(.green)
                    
                    Text("歩数カウント中：\(isEasyRunning ? currentStep : 0) 歩")
                        .fontWeight(.medium)
                    
                    Spacer()
                }
                if task.difficulty == .easy && vm.challengeEasy < task.targetSteps{
                    Button(action:{
                        appState.lockMedium = !appState.lockMedium
                        appState.lockHard = !appState.lockHard
                        isEasyRunning ? onStop() : onStart()
                    }) {
                        Text(isEasyRunning ? "中止" : "チャレンジ")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "FF8C42")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(14)
                            .shadow(color: Color(hex: "F16A23").opacity(0.4), radius: 6, y: 4)
                        
                    }
                    .disabled(appState.lockEasy)
                }
                
                
            }
            .padding(16)
            .background(
                Group {
                    if appState.lockEasy {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray6))
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    }
                }
            )
            .blur(radius: appState.lockEasy ? 3 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: appState.lockEasy)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [Color.orange, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 6)
            .onAppear{
                vm.fetchChallengeEasy()
            }
            .onChange(of: vm.challengeEasy) { newValue in
                // Kiểm tra nếu giá trị mới đạt hoặc vượt mục tiêu
                if newValue >= task.targetSteps {
                    
                    vm.updateIndividualCount()
                    
                    if isEasyRunning {
                        onStop()
                    }
                    
                    withAnimation {
                        appState.lockMedium = false
                        appState.lockHard = false
                    }
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                    
                    
                }
            }
            if appState.lockEasy {
                Image(systemName: "lock.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
                    .transition(.scale.combined(with: .opacity))
            }
            
        }
        
    }
}
struct ChallengeCardViewMedium: View {
    let currentStep:Int
    let task: ChallengeTask
    let isMediumRunning: Bool
    let onStart: () -> Void
    let onStop: () -> Void
    @StateObject var vm = ChallengeViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        ZStack{
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(task.difficulty.rawValue)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.yellow.opacity(0.15))
                        .foregroundColor(.yellow)
                        .cornerRadius(8)
                    Spacer()
                    if vm.challengeMedium == task.targetSteps{
                        Text("達成")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex:"06FC50"))
                    }
                    
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("目標歩数")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(vm.challengeMedium)/\(task.targetSteps)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                HStack {
                    Image(systemName: "figure.walk")
                        .foregroundColor(.green)
                    
                    Text("歩数カウント中：\(isMediumRunning ? currentStep : 0)歩")
                        .fontWeight(.medium)
                    
                    Spacer()
                }
                if task.difficulty == .medium && vm.challengeMedium < task.targetSteps{
                    Button(action:{
                        appState.lockEasy = !appState.lockEasy
                        appState.lockHard = !appState.lockHard
                        isMediumRunning ? onStop() : onStart()
                    }){
                        Text(isMediumRunning ? "中止" : "チャレンジ")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "FF8C42")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(14)
                            .shadow(color: Color(hex: "F16A23").opacity(0.4), radius: 6, y: 4)
                    }
                    .disabled(appState.lockMedium)
                }
                
                
            }
            .padding(16)
            .background(
                Group {
                    if appState.lockMedium {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray6))
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    }
                }
            )
            .blur(radius: appState.lockMedium ? 3 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: appState.lockMedium)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [Color.orange, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 6)
            .onAppear{
                vm.fetchChallengeMedium()
            }
            .onChange(of: vm.challengeMedium) { newValue in
                // Kiểm tra nếu giá trị mới đạt hoặc vượt mục tiêu
                if newValue >= task.targetSteps {
                    
                    vm.updateIndividualCount()
                    
                    if isMediumRunning {
                        onStop()
                    }
                    
                    withAnimation {
                        appState.lockEasy = false
                        appState.lockHard = false
                    }
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                    
                    
                }
            }
            if appState.lockMedium {
                Image(systemName: "lock.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        
    }
}
struct ChallengeCardViewHard: View {
    let currentStep:Int
    let task: ChallengeTask
    let isHardRunning: Bool
    let onStart: () -> Void
    let onStop: () -> Void
    @StateObject var vm = ChallengeViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        ZStack{
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(task.difficulty.rawValue)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.15))
                        .foregroundColor(.red)
                        .cornerRadius(8)
                    Spacer()
                    if vm.challengeHard == task.targetSteps{
                        Text("達成")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(hex:"06FC50"))
                    }
                }
                // 🎯 TARGET
                VStack(alignment: .leading, spacing: 6) {
                    Text("目標歩数")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("\(vm.challengeHard)/\(task.targetSteps)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                // 🚶 CURRENT STEPS
                HStack {
                    Image(systemName: "figure.walk")
                        .foregroundColor(.green)
                    
                    Text("歩数カウント中：\(isHardRunning ? currentStep : 0)")
                        .fontWeight(.medium)
                    
                    Spacer()
                }
                if task.difficulty == .hard && vm.challengeHard < task.targetSteps{
                    Button(action:{
                        appState.lockEasy = !appState.lockEasy
                        appState.lockMedium = !appState.lockMedium
                        isHardRunning ? onStop() : onStart()
                    }){
                        Text(isHardRunning ? "中止" : "チャレンジ")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "FF8C42")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(14)
                            .shadow(color: Color(hex: "F16A23").opacity(0.4), radius: 6, y: 4)
                        
                    }
                    .disabled(appState.lockHard)
                }
                
                
            }
            .padding(16)
            .background(
                Group {
                    if appState.lockHard {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray6))
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    }
                }
            )
            .blur(radius: appState.lockHard ? 3 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: appState.lockHard)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [Color.orange, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 6)
            .onAppear{
                vm.fetchChallengeHard()
            }
            .onChange(of: vm.challengeHard) { newValue in
                // Kiểm tra nếu giá trị mới đạt hoặc vượt mục tiêu
                if newValue >= task.targetSteps {
                    
                    vm.updateIndividualCount()
                    
                    if isHardRunning {
                        onStop()
                    }
                    
                    withAnimation {
                        appState.lockMedium = false
                        appState.lockEasy = false
                    }
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                    
                    
                }
            }
            if appState.lockHard {
                Image(systemName: "lock.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        
    }
}
struct ChallengeHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Nền tối mờ ảo theo phong cách app thể thao hiện đại
            Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                // Thanh điều hướng trên cùng
                HStack {
                    Text("ヘルプ")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.bottom, 8)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Thẻ Cá nhân
                        HelpCardView(
                            title: "個人",
                            icon: "person.fill",
                            color: .orange,
                            description: "毎週、過去1週間の歩行データをもとに、3段階のチャレンジを自動で設定します。達成することで、自分の成長を実感できます。"
                        )
                        
                        // Thẻ Cộng đồng
                        HelpCardView(
                            title: "コミュニティ",
                            icon: "figure.run.square.stack.fill",
                            color: .blue,
                            description: "全ユーザーの平均データとあなたのレベルをもとに、みんなが同じ目標に挑戦できる設定です。仲間と一緒に限界を超えましょう。"
                        )
                        
                        // Câu châm ngôn thể thao
                        Text("Ready to push your limits?")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                            .padding(.top, 20)
                    }
                }
            }
            .padding(24)
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible) // Hiển thị thanh kéo cho sheet
    }
}

// Subview để tạo các thẻ (Cards) phong cách thể thao
struct HelpCardView: View {
    let title: String
    let icon: String
    let color: Color
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(color.gradient) // Gradient nhẹ
                    .cornerRadius(10)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
            }
            
            Text(description)
                .font(.subheadline)
                .lineSpacing(4)
                .foregroundColor(.primary.opacity(0.8))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        // Tạo đường viền mảnh cho thẻ
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}
struct SportyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0) // Nhấn vào thì thu nhỏ lại
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
struct ChallengePage: View {
    // 1. Biến @State để lưu trữ tab đang được chọn
    @State private var selectedTab: TabChallenge = .individual
    // Mảng chứa tất cả các Tab để dễ dàng lặp qua
    private let tabs: [TabChallenge] = [.individual, .community]
    @State private var showAlert = false
    @StateObject var vm = ChallengeViewModel()
    @StateObject private var paceService = PaceService()
    @StateObject var vmRun = RunRecordViewModel()
    @State private var isRunning = false
    //    Dropdown
    @State private var showHelp = false
    
    var body: some View {
        NavigationStack{
            VStack{
                //Header
                HeaderView()
                //TabView
                VStack(alignment: .leading,spacing: 0) {
                    HStack{
                        VStack{
                            // Tiêu đề Tab
                            HStack(spacing: 40) { // Điều chỉnh khoảng cách giữa các Tab
                                ForEach(tabs, id: \.self) { tab in
                                    TabButton(title: tab.rawValue, isSelected: selectedTab == tab) {
                                        // Hành động khi nút được bấm: chuyển đổi Tab
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedTab = tab
                                        }
                                    }
                                    //(UIScreen.main.bounds.width - 280) / 3  will be the width of individual tab
                                    .frame(width: tab == .individual ? (UIScreen.main.bounds.width - 250) / 3  : UIScreen.main.bounds.width - 250,alignment: .leading)
                                    
                                }
                                Spacer() // Đẩy các Tab về phía bên trái
                            }
                            // Đường gạch chân (Indicator)
                            ZStack(alignment: .leading) {
                                // Thanh nền (màu trắng hoặc trong suốt)
                                Rectangle()
                                    .fill(Color.clear)
                                    .frame(height: 3)
                                
                                // Thanh gạch chân di chuyển (Indicator)
                                Rectangle()
                                    .fill(Color(red: 236/255, green: 130/255, blue: 59/255)) // Màu cam/nâu như hình
                                    .frame(width: selectedTab == .individual ? (UIScreen.main.bounds.width - 250) / 3 : UIScreen.main.bounds.width - 250, height: 3) // Điều chỉnh chiều rộng Indicator
                                    .offset(x: indicatorOffset(width: ( UIScreen.main.bounds.width - 250 ) / 3))
                            }
                        }
                        Spacer()
                        Button {
                            showHelp = true
                        } label: {
                            Image(systemName: "questionmark.circle.fill") // Dùng bản fill để trông hiện đại hơn
                                .symbolRenderingMode(.hierarchical)
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.orange) // Sử dụng màu cam để đồng bộ với Logo
                                .background(
                                    Circle()
                                        .fill(Color.orange.opacity(0.1)) // Tạo vòng nền mờ xung quanh
                                        .frame(width: 36, height: 36)
                                )
                        }
                        .buttonStyle(SportyButtonStyle()) // Thêm hiệu ứng nhấn đặc trưng
                    }
                    .sheet(isPresented: $showHelp) {
                        ChallengeHelpSheet()
                    }
                    
                    
                    
                    
                }
                .padding()
                .padding(.bottom,20)
                
                if selectedTab == .individual{
                    ScrollView{
                        VStack{
                            ForEach(vm.challengeTask,id:\.id) { task in
                                challengeCard(task: task)
                            }
                        }
                    }
                    
                    .padding()
                    .onAppear{
                        Task{
                            try await vm.generateChallengeTasks()
                            try await vm.fetchUserLevel()
                            try await vm.assignExistingChallengeByLevel(userLevel : vm.userLevel ?? "")
                        }
                    }
                }
                else{
                    VStack{
                        HStack {
                            Image(systemName: "figure.run")
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: "2E86DE")) // xanh thể thao
                            
                            Text("今週の課題")
                                .font(.system(size: 32, weight: .bold))
                            
                            Spacer()
                        }
                        .padding(.bottom, 10)
                        
                        
                        VStack(spacing: 16) {
                            
                            if let challenge = vm.challenges.first {
                                // Trích xuất số mục tiêu an toàn
                                let targetGoal = Int(challenge.title.filter { $0.isNumber }) ?? 0
                                let isCompleted = challenge.progress >= targetGoal
                                
                                VStack(alignment: .leading, spacing: 16) {
                                    // 🏆 Title & Status Badge
                                    HStack {
                                        Text(challenge.title)
                                            .font(.system(size: 26, weight: .bold))
                                            .foregroundColor(Color(hex: "F16A23"))
                                        
                                        Spacer()
                                        
                                        if isCompleted {
                                            Text("達成")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.green)
                                                .foregroundColor(.white)
                                                .cornerRadius(6)
                                                .onAppear{
                                                    vm.updateCommunityChallenge()
                                                }
                                        }
                                            
                                    }

                                    // 📊 Progress Section
                                    if isCompleted {
                                        // Giao diện khi đã xong
                                        HStack {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundColor(.green)
                                                .font(.title)
                                            Text("おめでとうございます！目標を達成しました。")
                                                .font(.headline)
                                                .foregroundColor(.secondary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.vertical, 10)
                                    } else {
                                        // Giao diện khi đang tiến hành
                                        HStack {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text("現在の進捗")
                                                    .font(.system(size: 16, weight: .bold)) // Chỉnh lại size cho cân đối
                                                    .foregroundColor(.secondary)
                                                
                                                Text("\(challenge.progress)")
                                                    .font(.system(size: 28, weight: .black, design: .rounded))
                                            }
                                            
                                            Spacer()
                                            
                                            VStack(alignment: .trailing, spacing: 6) {
                                                Text("今日の歩数")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                                
                                                Text("\(paceService.steps)")
                                                    .font(.title2)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(Color(hex: "2E86DE"))
                                            }
                                        }
                                    }

                                    // ⏱ Remaining time & Progress Bar (Thêm thanh tiến trình cho "thể thao")
                                    VStack(spacing: 8) {
                                        ProgressView(value: Double(challenge.progress), total: Double(targetGoal))
                                            .tint(isCompleted ? .green : .orange)
                                            .scaleEffect(x: 1, y: 2, anchor: .center) // Làm thanh progress dày hơn
                                        
                                        HStack {
                                            Spacer()
                                            Text("残り \(challenge.leftTime) 日")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                            }
                            else{
                                Text("コミュニティチャレンジを準備中です。少々お待ちください。。")
                            }
                        }
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "FFF1E8"),
                                    Color(hex: "EAF2FB")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.1), radius: 6, y: 4)
                        
                        if let challenge = vm.challenges.first{
                            Button(action: {
                                if isRunning {
                                    paceService.stopCounting()
                                    isRunning = false
                                    
                                    guard let challenge = vm.challenges.first else { return }
                                    let steps = paceService.steps
                                    let today = vmRun.todayDateAndLabel()
                                    Task {
                                        do {
                                            // 1️⃣ Update challenge progress
                                            try await vmRun.updateProgress(for: challenge.id, steps: steps)
                                            print("✅ Updated challenge progress: \(steps)")
                                            
                                            // 2️⃣ Update run records
                                            try await vmRun.updateRunRecord(steps: steps)
                                            try await vmRun.updateRunRecordMonth(steps: steps)
                                            try await vmRun.updateYearlyStepByMonth(steps: steps)
                                            try await vmRun.updateMaxDistance(newDistance: paceService.distance / 1000)
                                            try await vmRun.updateWorkoutResult()
                                            try await vmRun.appendHistoryStepSafe(date: today.date,label: today.label, steps: paceService.steps)
                                            print("✅ Updated all run records")
                                            
                                            // 3️⃣ Reset paceService
                                            paceService.steps = 0
                                            
                                            // 4️⃣ Reload challenges
                                            if let userId = Auth.auth().currentUser?.uid {
                                                await vm.fetchChallenges(for: userId)
                                            }
                                        } catch {
                                            print("❌ Failed to update:", error)
                                        }
                                    }
                                } else {
                                    paceService.startCounting()
                                    isRunning = true
                                }
                            }) {
                                HStack {
                                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                                    Text(isRunning ? "中止" : "チャレンジ")
                                        .fontWeight(.bold)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "F16A23"),
                                            Color(hex: "FF8C42")
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(14)
                                .shadow(color: Color(hex: "F16A23").opacity(0.4), radius: 6, y: 4)
                            }
                            .padding(.top, 10)
                        }
                        
                        
                        
                        
                    }
                    .padding()
                    .onAppear{
                        guard let userId = Auth.auth().currentUser?.uid else{
                            return
                        }
                        vm.fetchChallenges(for: userId)
                        print("Challenge CHeck \(vm.challenges)")
                    }
                    
                }
                
                Spacer()
            }
            
        }
        
        
        
    }
    @ViewBuilder
    private func challengeCard(task: ChallengeTask) -> some View {
        switch task.difficulty {
        case .easy:
            ChallengeCardView(
                currentStep: paceService.steps,
                task: task,
                isEasyRunning: vm.isEasyRunning,
                onStart: {
                    paceService.startCounting()
                    vm.isEasyRunning = true
                },
                onStop: {
                    paceService.stopCounting()
                    vm.commitEasyChallenge(
                        steps: paceService.steps,
                        target: task.targetSteps
                    )
                    vm.isEasyRunning = false
                    let today = vmRun.todayDateAndLabel()
                    Task {
                        do {
                            try await vmRun.updateRunRecord(steps: paceService.steps)
                            try await vmRun.updateRunRecordMonth(steps: paceService.steps)
                            try await vmRun.updateYearlyStepByMonth(steps: paceService.steps)
                            try await vmRun.updateMaxDistance(newDistance: paceService.distance/1000)
                            try await vmRun.updateWorkoutResult()
                            try await vmRun.appendHistoryStepSafe(date: today.date,label: today.label, steps: paceService.steps)
                        } catch {
                            print("❌ Error:", error)
                        }
                    }
                    paceService.steps = 0
                }
            )
            
        case .medium:
            ChallengeCardViewMedium(
                currentStep: paceService.steps,
                task: task,
                isMediumRunning: vm.isMediumRunning,
                onStart: {
                    paceService.startCounting()
                    vm.isMediumRunning = true
                },
                onStop: {
                    paceService.stopCounting()
                    vm.commitMediumChallenge(
                        steps: paceService.steps,
                        target: task.targetSteps
                    )
                    vm.isMediumRunning = false
                    let today = vmRun.todayDateAndLabel()
                    Task {
                        do {
                            try await vmRun.updateRunRecord(steps: paceService.steps)
                            try await vmRun.updateRunRecordMonth(steps: paceService.steps)
                            try await vmRun.updateYearlyStepByMonth(steps: paceService.steps)
                            try await vmRun.updateMaxDistance(newDistance: paceService.distance/1000)
                            try await vmRun.updateWorkoutResult()
                            try await vmRun.appendHistoryStepSafe(date: today.date,label: today.label, steps: paceService.steps)
                        } catch {
                            print("❌ Error:", error)
                        }
                    }
                    paceService.steps = 0
                }
            )
            
        case .hard:
            ChallengeCardViewHard(
                currentStep: paceService.steps,
                task: task,
                isHardRunning: vm.isHardRunning,
                onStart: {
                    paceService.startCounting()
                    vm.isHardRunning = true
                },
                onStop: {
                    paceService.stopCounting()
                    vm.commitHardChallenge(
                        steps: paceService.steps,
                        target: task.targetSteps
                    )
                    vm.isHardRunning = false
                    let today = vmRun.todayDateAndLabel()
                    Task {
                        do {
                            try await vmRun.updateRunRecord(steps: paceService.steps)
                            try await vmRun.updateRunRecordMonth(steps: paceService.steps)
                            try await vmRun.updateYearlyStepByMonth(steps: paceService.steps)
                            try await vmRun.updateMaxDistance(newDistance: paceService.distance/1000)
                            try await vmRun.updateWorkoutResult()
                            try await vmRun.appendHistoryStepSafe(date: today.date,label: today.label, steps: paceService.steps)
                        } catch {
                            print("❌ Error:", error)
                        }
                    }
                    paceService.steps = 0
                }
            )
        }
    }
    // Hàm tính toán độ dịch chuyển (offset) của Indicator
    func indicatorOffset(width: CGFloat) -> CGFloat {
        let indicatorWidth: CGFloat = width
        print(indicatorWidth)
        // Vị trí cố định cho mỗi Tab
        switch selectedTab {
        case .individual:
            // Vị trí bắt đầu (căn chỉnh giữa chữ "個" và "人")
            return 0
        case .community:
            // Dịch chuyển sang Tab Cộng đồng
            // (Khoảng cách giữa 2 tab) + (Khoảng cách padding ban đầu)
            return  indicatorWidth + 40 // 40 là spacing giữa 2 Tab
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 20, weight: .bold)) // Kích thước chữ lớn
                .foregroundColor(.black)
                .opacity(isSelected ? 1.0 : 0.4) // Tab không được chọn sẽ mờ hơn
        }
    }
}

#Preview {
    ChallengePage()
}
