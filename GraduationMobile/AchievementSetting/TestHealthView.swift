//
//  TestHealthView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI

struct TestHealthView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var distanceText: String = ""
    @State private var vo2max: Double?
    @State private var level: String = ""
    @StateObject private var tracker = PaceService()
    @StateObject var timer = TimeVO2()
    @EnvironmentObject var vm: UserMarathonViewModel
    @EnvironmentObject var appState:AppState
    var body: some View {
        VStack{
            Text("自分の体力をテストしましょう")
                .font(.system(size: 20,weight: .bold))
                .padding(.bottom,40)
            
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
                .padding(.bottom,15)
                CircularTimerView(timer: timer)
            }
            .onAppear {
                tracker.startCounting()
            }
            .onDisappear {
                tracker.stopCounting()
            }
            
            if let vo2 = vo2max {
                HStack {
                    Text("レベル: \(appState.level)")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .tracking(1.2)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
                .background(
                    Capsule()
                        .fill(Color.green)
                )
                .foregroundColor(.white)
            }
           
            if timer.timeRemaining == 0{
                NavigationLink(destination:AchievementSettingMarathonView()){
                    Text("次へ")
                        .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                        .font(.system(size: 17, weight: .bold))
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "F16A23"),
                                    Color(hex: "FF8A3D")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(14)
                        .shadow(
                            color: Color(hex: "F16A23").opacity(0.35),
                            radius: 10,
                            y: 5
                        )
                        
                }
                .onAppear{
                    calculateVO2Max()
                }
            }
            Button(action:{
                dismiss()
            }){
                Text("戻る")
                    .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.white)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "23B7F1"),
                                Color(hex: "2FB7FF")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(
                        color: Color(hex: "23B7F1").opacity(0.35),
                        radius: 8,
                        y: 4
                    )
                
            }
            .padding(.top,20)
            .padding(.bottom, 30)
         
            
        }
        .padding()
        
        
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
    private func calculateVO2Max() {
        guard let distance = Double(String(format: "%.2f", tracker.distance)) else { return }
        let vo2 = (distance - 504.9)/44.73
        vo2max = vo2
        
        // Phân loại level
        if vm.gender == "男性" {
            switch vo2 {
            case ...51:
                appState.level = "初心者"
            case 52...56:
                appState.level = "中級"
            default:
                appState.level = "上級"
            }
        } else { // 女性
            switch vo2 {
            case ...43:
                appState.level = "初心者"
            case 44...48:
                appState.level = "中級"
            default:
                appState.level = "上級"
            }
        }
    }
}

//#Preview {
//    TestHealthView()
//}
