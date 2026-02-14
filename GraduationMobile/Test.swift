//
//  Test.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/12.
//

import SwiftUI

struct Test: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @StateObject private var vm = ManagerStore(totalSeconds: 1 * 60) // ví dụ 1 phút
    @State private var showFocusGuide = false
    var body: some View {
        VStack{
            VStack(spacing: 20) {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                Text("Bật chế độ Không làm phiền")
                    .font(.title2)
                    .bold()
                Text("Để tránh bị gián đoạn khi chạy, hãy bật Focus Mode hoặc chế độ Do Not Disturb trong Trung tâm điều khiển.")
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button("Cách bật Focus Mode") {
                    // Gợi ý: mở hướng dẫn hoặc hiển thị modal
                    showFocusGuide = true
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding()
            VStack(spacing: 24) {
                Text(timeString(from: vm.remainingSeconds))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .monospacedDigit()
                
                HStack(spacing: 16) {
                    Button(action: { vm.start() }) {
                        Label("Start", systemImage: "play.fill")
                            .padding()
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(10)
                    }
                    Button(action: { vm.pause() }) {
                        Label("Pause", systemImage: "pause.fill")
                            .padding()
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(10)
                    }
                    Button(action: { vm.resume() }) {
                        Label("Resume", systemImage: "play.circle")
                            .padding()
                            .background(Color.blue.opacity(0.15))
                            .cornerRadius(10)
                    }
                    Button(action: { vm.stop() }) {
                        Label("Stop", systemImage: "stop.fill")
                            .padding()
                            .background(Color.red.opacity(0.15))
                            .cornerRadius(10)
                    }
                }
            }
            .padding()
        }
        .overlay {
            Group {
                if showFocusGuide {
                    FocusModeGuideModal(isPresented: $showFocusGuide)
                }
            }
        }
      
    }
    private func timeString(from seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
}
struct FocusModeGuideModal: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4) // background mờ
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                
                Image(systemName: "moon.zzz.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                
                Text("Tăng sự tập trung khi chạy")
                    .font(.title2)
                    .bold()
                    .multilineTextAlignment(.center)
                
                Text("""
Để tránh bị gián đoạn, hãy bật chế độ 'Không làm phiền' hoặc Focus Mode:
1️⃣ Vuốt xuống Trung tâm điều khiển.
2️⃣ Nhấn vào biểu tượng 'Focus'.
3️⃣ Chọn 'Do Not Disturb' hoặc tạo Focus Mode riêng cho chạy bộ.
""")
                .multilineTextAlignment(.leading)
                .padding()
                
                Button(action: {
                    isPresented = false
                }) {
                    Text("Đã hiểu")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
            .background(Color(UIColor.systemBackground))
            .cornerRadius(20)
            .padding(.horizontal, 30)
        }
    }
}

#Preview {
    Test()
}
