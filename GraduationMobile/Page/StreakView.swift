//
//  StreakView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/09.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
struct StreakView: View {
    
    @StateObject private var vm = WeatherViewModel()
    @Environment(\.dismiss) var dismiss
    func updateLastWorkoutDate() async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ Chưa đăng nhập")
            return
        }
        
        let db = Firestore.firestore()
        
        try await db.collection("users")
            .document(userId)
            .updateData([
                "checkWeatherToday": true,
                "lastWorkoutDate": FieldValue.serverTimestamp()
            ])
        
        print("✅ lastWorkoutDate updated")
    }
    var body: some View {
        VStack(spacing: 24) {
            Text("今日もランニングしますか？")
                .font(.system(size: 24,weight: .bold))
                .frame(maxWidth: .infinity,alignment: .leading)
            // 🏃‍♂️ Run button
            Button {
                AppState.shared.navigateToStreak = false
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "figure.run")
                        .font(.title2)
                    
                    Text("今日も走る")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [.orange, .red],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(16)
            .shadow(color: .orange.opacity(0.35), radius: 8, y: 4)
            
            Button {
                AppState.shared.navigateToStreak = false
                Task{
                    try await self.updateLastWorkoutDate()
                }
                
                // vm.updateStreak(status: .skippedWeather, weather: "rain")
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "cloud.rain")
                        .font(.title3)
                    
                    Text("悪天候のため休む")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [.blue, .cyan],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(16)
            .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
            Spacer()
        }
        .onAppear{
            print("Hello")
        }
        .padding()
    }
}

#Preview {
    StreakView()
}
