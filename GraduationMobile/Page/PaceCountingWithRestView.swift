//
//  PaceCountingWithRestView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/02/04.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
enum RunPhase {
    case running
    case resting
}
struct PaceCountingWithRestView: View {
    @StateObject private var tracker = PaceService()
    @StateObject private var timeManager = TimeManager()
    @StateObject private var vm = RunRecordViewModel()
    @State private var isPaused = false
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var appState:AppState
    // MARK: - Phase & Time
    @State private var phase: RunPhase = .running
    @State private var runningSeconds  = 0     // đếm 5 phút chạy
    @State private var restingSeconds = 0     // đếm 2 phút nghỉ
    
    // MARK: - Inactive detect
    @State private var lastSteps = 0
    @State private var lastStepChangeTime = Date()
    @State private var showWarning = false
    
    // MARK: - Timer
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let inactiveTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    // MARK: - Constants
    @State private var runLimit  = 1 * 60        // 5 phút
    let restLimit = 5 * 60     // 2 phút
    let warningDelay = 10        // dừng 10s thì cảnh báo
    @State private var remainingInactiveSeconds = 120   // 2 phút
    @State private var isFailed = false
    @State private var showAlert = false
    @State private var aimKm: Double = 0
    var currentKm: Double {
        tracker.distance / 1000
    }
    var progress: Double {
        aimKm > 0 ? min(currentKm / aimKm, 1.0) : 0
    }
    func fetchPracticeTime() async throws -> Double {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "NoUser", code: -1)
        }

        let doc = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()

        let user = try doc.data(as: UserProfile.self)
        return user.practiceTime ?? 0
    }
    @MainActor
    func loadPracticeTime() async {
        do {
            let time = try await fetchPracticeTime()
            self.runLimit = Int(time * 60)
        } catch {
            print("❌ Fetch practiceTime failed:", error)
        }
    }
    var body: some View {
        
        VStack{
            VStack(spacing: 24) {
     
                VStack{
                    Text("進捗")
                        .frame(maxWidth: .infinity,alignment: .leading)
                        .padding(.horizontal)
                    HStack {
                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .tint(Color(hex: "06FC50"))
                        Text(String(format: "%.1f KM", aimKm))
                            .font(.caption.bold())
                    }
                    .padding(.horizontal)
                }
                .padding()

                // ===== PHASE BADGE =====
                Text(phase == .running ? "🏃 運動中" : "🛌 休憩")
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(phase == .running ? Color.orange : Color.blue)
                    )

                // ===== TIMER MAIN =====
                VStack(spacing: 8) {
                    Text("時間")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(
                        phase == .running
                        ? formatTime(Int(runLimit - runningSeconds))
                        : formatTime(restLimit - restingSeconds)
                    )
                    .font(.system(size: 44, weight: .bold))
                    .foregroundColor(phase == .running ? .orange : .blue)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
                )

                // ===== STATS =====
                HStack(spacing: 16) {

                    statCard(
                        icon: "figure.walk",
                        title: "歩数",
                        value: "\(tracker.steps)",
                        color: .orange
                    )

                    statCard(
                        icon: "location.fill",
                        title: "距離",
                        value: String(format: "%.2f m", tracker.distance),
                        color: .blue
                    )
                }
                if showWarning {
                    VStack(spacing: 12) {
                        Text("⏸️ 停止中")
                            .font(.headline)
                        
                        Text("残り \(formatTime(remainingInactiveSeconds))")
                            .font(.title)
                            .bold()
                        
                        Text("ランニングを続けてください!")
                            .font(.subheadline)
                      
                    }
                    .padding()
                    .background(Color.black.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }else{
                    Text("もう少し頑張ってね。。。")
                        .font(.system(size: 20))
                        .fontWeight(.bold)
                    Button(action:{
                        showAlert = true
                    }){
                        Text("諦める")
                            .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                            .background(Color(hex:"FF090E"))
                            .foregroundColor(Color.white)
                            .fontWeight(.bold)
                            .cornerRadius(10)
                            .padding(.bottom,20)
                    }
                    .alert("確認すると、最初からやり直しますので大丈夫ですか？", isPresented: $showAlert) {
                        Button("Cancel", role: .cancel) {}
                        Button("OK", role: .destructive) {
                            Task {
                                let steps = tracker.steps
                                let today = vm.todayDateAndLabel()
                                do{
                                    try await vm.updateRunRecord(steps: steps)
                                    try await vm.updateRunRecordMonth(steps: steps)
                                    try await vm.updateYearlyStepByMonth(steps: steps)
                                    try await vm.updateMaxDistance(newDistance: tracker.distance/1000)
                                    try await vm.updateWorkoutResult()
                                    try await vm.appendHistoryStepSafe(date: today.date, label: today.label, steps: steps)
                                }
                                catch {
                                   print("❌ Error:", error)
                               }
                            }
                            dismiss()
                        }
                    }
                }
                // ✅ CHỈ HIỂN THỊ KHI HOÀN THÀNH
                   if progress >= 1.0 {
                       Button {
                           Task {
                               let steps = tracker.steps
                               let today = vm.todayDateAndLabel()
                               do{
                                   try await appState.removeSession(
                                       sessionIndex: appState.challengeIndex
                                   )
                                   try await vm.updateRunRecord(steps: steps)
                                   try await vm.updateRunRecordMonth(steps: steps)
                                   try await vm.updateYearlyStepByMonth(steps: steps)
                                   try await vm.updateMaxDistance(newDistance: tracker.distance/1000)
                                   try await vm.updateWorkoutResult()
                                   try await vm.appendHistoryStepSafe(date: today.date, label: today.label, steps: steps)
                               }
                               catch {
                                  print("❌ Error:", error)
                              }
                               
                           }
                           
                       } label: {
                           Text("完了")
                               .fontWeight(.bold)
                               .frame(maxWidth: .infinity)
                               .padding()
                               .background(Color.green)
                               .foregroundColor(.white)
                               .cornerRadius(12)
                               .padding(.horizontal)
                       }
                       .onAppear{
                           isPaused = true
                           showWarning = false
                           remainingInactiveSeconds = 0
                       }
                   }
                   
            }
            .onAppear{
                Task{
                    await self.loadPracticeTime()
                }
              
            }
            .padding()
            .onChange(of: showWarning) { isShowing in
                if isShowing {
                    isPaused = true   // ⏸ pause timer
                } else {
                    isPaused = false // ▶️ resume timer
                }
            }
            .onChange(of: tracker.steps) { newSteps in
                guard showWarning else { return }
                
                // Người dùng đã chạy lại
                showWarning = false
                isPaused = false
                remainingInactiveSeconds = 120
                lastStepChangeTime = Date()
                lastSteps = newSteps
            }
            .animation(.easeInOut, value: showWarning)
            // MARK: - Lifecycle
            .onAppear {
                tracker.startCounting()
                lastSteps = tracker.steps
                lastStepChangeTime = Date()
            }
            
            .onDisappear {
                tracker.stopCounting()
            }
            
            // MARK: - Main Timer Logic
            .onReceive(timer) { _ in
                guard !isPaused else { return }
                switch phase {
                case .running:
                    handleRunning()
                case .resting:
                    handleResting()
                }
            }
            .onReceive(inactiveTimer) { _ in
                guard showWarning, !isFailed else { return }
                
                remainingInactiveSeconds -= 1
                
                if remainingInactiveSeconds <= 0 {
                    failRun()
                }
                
            }
        }
        .onAppear{
            tracker.startCounting()
            lastStepChangeTime = Date()
            lastSteps = tracker.steps
            aimKm = extractAimKm(from: appState.sessionRun)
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
        
        
    
    }
    private func extractAimKm(from text: String) -> Double {
        let regex = try! NSRegularExpression(
            pattern: #"\((\d+(?:\.\d+)?)KM\)"#
        )

        guard
            let match = regex.firstMatch(
                in: text,
                range: NSRange(text.startIndex..., in: text)
            ),
            let range = Range(match.range(at: 1), in: text)
        else {
            return 0
        }

        return Double(text[range]) ?? 0
    }
    
    // MARK: - Running Logic (5 phút)
    private func handleRunning() {
        runningSeconds += 1
        guard !isFailed else { return }
        // ===== Detect movement =====
        if tracker.steps != lastSteps {
            lastSteps = tracker.steps
            lastStepChangeTime = Date()
            remainingInactiveSeconds = 120
            showWarning = false
            return
        }
        let inactiveTime = Int(Date().timeIntervalSince(lastStepChangeTime))
        
        if  inactiveTime >= warningDelay{
            showWarning = true
        }
        
        
        // ===== Switch to rest =====
        if runningSeconds >= runLimit {
            phase = .resting
            restingSeconds = 0
            showWarning = false
            remainingInactiveSeconds = 120
        }
    }
    
    // MARK: - Resting Logic (2 phút)
    private func handleResting() {
        restingSeconds += 1
        showWarning = false
        remainingInactiveSeconds = 120
        if restingSeconds >= restLimit {
            phase = .running
            runningSeconds = 0
            lastStepChangeTime = Date()
            lastSteps = tracker.steps
        }
    }
    
    // MARK: - Helper
    private func failRun() {
        isFailed = true
        tracker.stopCounting()
        timeManager.stop()
        print("❌ FAIL: inactive over 2 minutes")
    }
    
    
    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    @ViewBuilder
    func statCard(
        icon: String,
        title: String,
        value: String,
        color: Color
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text(value)
                .font(.title3.bold())
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.12))
        )
    }
}

#Preview {
    PaceCountingWithRestView()
}
