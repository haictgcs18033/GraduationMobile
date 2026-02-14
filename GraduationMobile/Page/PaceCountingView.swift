

import SwiftUI
import FirebaseFirestore

struct PaceCountingView: View {
    @StateObject private var tracker = PaceService()
    @StateObject private var timeManager = TimeManager()
    @StateObject private var vm = RunRecordViewModel()
    @Environment(\.dismiss) var dismiss
    //    Checkinng Wait for 2 minute
    @State private var lastSteps: Int = 0
    @State private var lastStepChangeTime: Date = Date()
    @State private var remainingSeconds: Int = 120
    @State private var showInactiveWarning = false
    @State private var isFailed = false
    @EnvironmentObject var appState:AppState
    let warningDelay: Int = 10
    let inactivityTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var aimKm: Double = 0
    var currentKm: Double {
        tracker.distance / 1000
    }

    var progress: Double {
        aimKm > 0 ? min(currentKm / aimKm, 1.0) : 0
    }

    var body: some View {
        VStack{
            VStack(spacing: 20) {
                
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
               
               
                ChallengeTimerViewCopy(
                    appState:appState,
                    timerManager: timeManager,
                    tracker:tracker,
                    progressAim: progress,
                    onFinished: {
                        let steps = tracker.steps   // ✅ lấy tại View cha
                        let today = vm.todayDateAndLabel()
                        Task {
                            do {
                                try await vm.updateRunRecord(steps: steps)
                                try await vm.updateRunRecordMonth(steps: steps)
                                try await vm.updateYearlyStepByMonth(steps: steps)
                                try await vm.updateMaxDistance(newDistance: tracker.distance/1000)
                                try await vm.updateWorkoutResult()
                                try await vm.appendHistoryStepSafe(date: today.date, label: today.label, steps: steps)
                            } catch {
                                print("❌ Error:", error)
                            }
                        }
                    }
                )
                // ===== Inactive Countdown Overlay =====
                if showInactiveWarning {
                    VStack(spacing: 12) {
                        Text("⏸️ 停止中")
                            .font(.headline)
                        
                        Text("残り \(formatTime(remainingSeconds))")
                            .font(.title)
                            .bold()
                        
                        Text("ランニングを続けてください!")
                            .font(.subheadline)
                    }
                    .padding(20)
                    .background(Color.black.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .transition(.opacity)
                    
                }
            }
            .onChange(of: showInactiveWarning) { isShowing in
                if isShowing {
                    timeManager.stop()   // ⏸ pause timer
                } else {
                    timeManager.start()  // ▶️ resume timer
                }
            }
            .onAppear {
                tracker.startCounting()
                lastStepChangeTime = Date()
                lastSteps = tracker.steps
                
            }
            .onDisappear {
                tracker.stopCounting()
            }
            .onReceive(inactivityTimer) { _ in
                guard !isFailed else { return }
               
                if tracker.steps != lastSteps {
                    // 🏃 Người dùng đang chạy
                    lastSteps = tracker.steps
                    lastStepChangeTime = Date()
                    
                    remainingSeconds = 120
                    showInactiveWarning = false
                } else {
                    // 🛑 Người dùng dừng
                    let inactiveTime = Int(Date().timeIntervalSince(lastStepChangeTime))
                    remainingSeconds = max(120 + 10 - inactiveTime, 0)
                    if appState.isChallengeRunning{
                        if inactiveTime >= warningDelay {
                            showInactiveWarning = true
                        } else {
                            showInactiveWarning = false
                        }
                    }else{
                        showInactiveWarning = false
                    }
                    
                    
                    if remainingSeconds == 0 {
                        failRun()
                    }
                }
            }
            .alert("失敗", isPresented: $isFailed) {
                Button("OK") {
                    tracker.stopCounting()
                    dismiss()
                }
            } message: {
                Text("2分以上止まった")
            }
            
        }
        .onAppear{
                tracker.startCounting()
                lastStepChangeTime = Date()
                lastSteps = tracker.steps
                aimKm = extractAimKm(from: appState.sessionRun)
            
        }
        .padding()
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
    // MARK: - Helpers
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
    PaceCountingView()
}
