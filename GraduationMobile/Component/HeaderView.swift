//
//  HeaderView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import SwiftUI
import FirebaseAuth
struct HeaderView: View {
    @StateObject var vm = NotificationViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            // 🧑 Avatar
            if let user = appState.currentUserTakeImage,
               let url = URL(string: user.avatar) {

                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 60, height: 60)

                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color(hex: "F16A23"),
                                                Color(hex: "2FB7FF")
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2
                                    )
                            )

                    default:
                        Image("logo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    }
                }
            }

            Spacer()

            // 🔔 Notification
            ZStack(alignment: .topTrailing) {

                Image(systemName: "bell.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .foregroundColor(Color(hex: "0A2A43")) // navy

                if vm.notifications.count > 0 {
                    Text("\(vm.notifications.count)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 18, height: 18)
                        .background(Color.red)
                        .clipShape(Circle())
                        .offset(x: 6, y: -6)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                vm.showNotification = true
            }
            .onAppear {
                vm.listenNotificationsRealtime()
            }
            .onDisappear {
                vm.stopListening()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Color.white
                .shadow(color: Color.black.opacity(0.05),
                        radius: 8, y: 6)
        )

        .sheet(isPresented: $vm.showNotification) {
            NotificationView()
                .presentationDetents([.medium,.large])
                .presentationDragIndicator(.visible)
        }
        .onAppear{
            guard let userId = Auth.auth().currentUser?.uid else{
                return
            }
            Task{
                try await appState.fetchUser(userId: userId)
            }
            
           
        }
    }
}

#Preview {
    HeaderView()
}
