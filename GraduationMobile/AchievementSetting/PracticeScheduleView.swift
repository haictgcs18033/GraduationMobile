//
//  PracticeScheduleView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/18.
//

import SwiftUI
import Firebase
import FirebaseAuth
import FirebaseFirestore
struct PracticeScheduleView: View {
    @StateObject var vm = ScheduleViewModel()
    @State var arrayResult = []
    @EnvironmentObject var appState:AppState
    @Environment(\.dismiss) var dismiss
    func formatSession(_ text: String) -> String {
        text
            .replacingOccurrences(of: " セッション", with: "\nセッション")
            .replacingOccurrences(of: "):", with: "):\n")
            .replacingOccurrences(of: "ウォームアップ", with: "\n > ウォームアップ")
            .replacingOccurrences(of: "メインラン", with: "\n\n > メインラン")
            .replacingOccurrences(of: "クールダウン", with: "\n\n > クールダウン")
            .trimmingCharacters(in: .whitespaces)
    }
    var body: some View {
        NavigationStack{
            if vm.isLoading{
                VStack(spacing:40){
                    ProgressView()
                }
            }else{
                VStack (alignment: .center){
                    Text("ありがとうございます 下は君のための練習スケジュールです。")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 20))
                        .fontWeight(.bold)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {

                            ForEach(vm.plans, id: \.self) { plan in
                                VStack(alignment: .leading, spacing: 12) {

                                    // Title
                                    Text(plan.title.uppercased())
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundColor(.green)

                                    Divider()

                                    // Sessions
                                    ScrollView {
                                        VStack(alignment: .leading, spacing: 8) {
                                            ForEach(plan.sessions, id: \.self) { session in
                                                Text("• \(formatSession(session))")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.primary)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                        }
                                    }
                                }
                                .padding(16)
                                .frame(width: 300, height: 260)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.green, lineWidth: 2)
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical,20)
                    }
                    Button(action:{
                        if let user = Auth.auth().currentUser{
                            print("\(user.uid)")
                            Task{
                                do{
                                    try await vm.settingSchedule(
                                        plans: vm.plans,
                                        user: user,
                                        age:appState.age,
                                        practiceSession:appState.countSession,
                                        practiceTime: appState.timeRunning,
                                        level: appState.level.isEmpty ? "初心者" : appState.level
                                    )
                                    print("Save success")
                                    DispatchQueue.main.async {
                                        appState.currentStep = "done"  // <- trigger redirect
                                    }
                                    
                                }catch{
                                    print("Save failed:",error.localizedDescription)
                                }
                            }
                            
                        }
                    }){
                        Text("受け取る")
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
                            .padding(.bottom,20)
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
                   
                }
            }
            
        }
        .onAppear{
            print("Important : \(appState.month),\(appState.year),\(appState.countSession),\(appState.timeRunning)")
            Task{
                if appState.selectedOption == "ダイエット"{
                    await vm.getPlanText(
                        weight:appState.weight,
                        weightLoss:appState.weightLost,
                        month: appState.month,
                        year: appState.year,
                        session: appState.countSession,
                        time: appState.timeRunning
                    )
                    print("Checking:\(vm.plans)")
                }else{
                    await vm.getPlanTextMarathon(level: appState.level, session: appState.countSession, timeRunning: appState.timeRunning)
                    print("Checking:\(vm.plans)")
                }
                
                
                
            }
        }
        .navigationBarBackButtonHidden()
        
        
    }
}

#Preview {
    PracticeScheduleView()
}
