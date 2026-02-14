//
//  ChallengeTimerViewClone.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/12.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct ChallengeTimerViewCopy: View {
    @ObservedObject var appState:AppState
    @ObservedObject var timerManager: TimeManager // Nhận từ bên ngoài
    @State private var firstTime: Bool = true
    @State private var showAlert: Bool = false
    @Environment(\.dismiss) var dismiss
    let tracker: PaceService
    var progressAim: Double
    let onFinished: () -> Void
    let totalTime: Double = 60
    var progress: Double {
        let elapsed = totalTime - timerManager.timeRemaining
        return min(max(elapsed / totalTime, 0), 1)
    }
    var timeString: String {
        let minutes = Int(timerManager.timeRemaining) / 60
        let seconds = Int(timerManager.timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    @StateObject private var vm = RunRecordViewModel()
   
    var body: some View {
        VStack{
           
            ZStack {
                // Kích thước của vòng tròn
                let size: CGFloat = 200
                
                // 1. Vòng tròn Nền (Grey Track)
                Circle()
                    .stroke(Color(hex: "06FC50"), lineWidth: 15)
                    .frame(width: size, height: size)
                
                // 2. Vòng tròn Tiến độ (Progress Track) - Sử dụng Trim
                Circle()
                    .trim(from: 0.0, to: progress) // Cắt vòng tròn từ 0 đến giá trị progress
                    .stroke(
                        // Màu sắc của thanh tiến độ
                        Color(hex: "D9D9D9"),
                        style: StrokeStyle(lineWidth: 15) // Đảm bảo đầu tròn
                    )
                    .frame(width: size, height: size)
                // Xoay 90 độ để bắt đầu từ trên cùng (góc 12 giờ)
                    .rotationEffect(.degrees(-90))
                // Sử dụng animation để chuyển động mượt mà
                    .animation(.linear(duration: 1), value: progress)
                
                
                // 4. Văn bản Thời gian (Text)
                Text(timeString)
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .foregroundColor(.black)
            }
            
        }
        .onAppear{
            Task{
                await timerManager.loadPracticeTime()
            }
           
        }
        if firstTime {
            Button(action:{
                firstTime = false
                timerManager.start()
                appState.isChallengeRunning = true
            }) {
                Text("開始")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .background(Color(hex:"F16A23"))
                    .foregroundColor(Color.white)
                    .fontWeight(.bold)
                    .cornerRadius(10)
                    .padding(.bottom,20)
            }
            
        }
        if timerManager.isRunning {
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
                    tracker.stopCounting()
                    onFinished()
                    timerManager.stop()
                    showAlert = false
                    dismiss()
                }
            }
            
        }
        
        if timerManager.timeRemaining == 0 &&  progressAim >= 1.0 {
            Button(action:{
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
                tracker.stopCounting()
                onFinished()
                dismiss()
            }) {
                Text("完了")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .background(Color(hex:"06FC50"))
                    .foregroundColor(Color.white)
                    .fontWeight(.bold)
                    .cornerRadius(10)
                    .padding(.bottom,20)
            }
                
        }
        else{
            Text("失敗しました")
            Button(action:{
                tracker.stopCounting()
                onFinished()
                dismiss()
            }){
                Text("閉じる")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .background(Color.red)
                    .foregroundColor(Color.white)
                    .fontWeight(.bold)
                    .cornerRadius(10)
            }
        }
    }
}


