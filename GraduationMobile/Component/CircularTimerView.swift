//
//  CircularTimerView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI
import Combine
class TimeVO2:ObservableObject{
    @Published var timeRemaining: Double
    @Published var isRunning = false
    @Published var testButton = false
    let totalTime: Double
    private var timer: Cancellable?
//    12 minuts -> 720
    init(totalTime: Double = 720) {
        self.totalTime = totalTime
        self.timeRemaining = totalTime
    }
    
    func start() {
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.stop()
                }
            }
    }
    
    func stop() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }
}
struct CircularTimerView: View {
    // Cờ trạng thái mới: Đang chạy hay đã dừng
    @ObservedObject var timer : TimeVO2
    
    @State private var firstTime: Bool = true
    
    var progress: Double {
        // Đảm bảo giá trị không vượt quá giới hạn 0-1
        let ratio = timer.timeRemaining / timer.totalTime
        return max(0, min(1, 1 - ratio))
    }
    
    var timeString: String {
        let minutes = Int(timer.timeRemaining) / 60
        let seconds = Int(timer.timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    var body: some View {
        VStack{
            ZStack {
                let size: CGFloat = 200
                
                // 1️⃣ Vòng nền xám
                Circle()
                    .stroke(Color(hex:"D9D9D9"), lineWidth: 15)
                    .frame(width: size, height: size)
                
                // 2️⃣ Vòng tiến độ xanh lá
                Circle()
                    .trim(from: 0.0, to: progress) // từ 0 → progress
                    .stroke(
                        Color(hex:"06FC50"),
                        style: StrokeStyle(lineWidth: 15, lineCap: .round)
                    )
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(-90)) // bắt đầu từ góc 12h
                    .animation(.linear(duration: 1), value: timer.timeRemaining)
                
                // 3️⃣ Text thời gian
                
                if timer.timeRemaining > 0.05{ Text(timeString) .font(.system(size: 40, weight: .bold, design: .monospaced)) .foregroundColor(.black) }else{ Image(systemName:"checkmark") .foregroundColor(Color(hex: "06FC50")) .font(.system(size: 48,weight: .bold, design: .monospaced)) }
            }
            .padding(.bottom,100)
            
            
            if  timer.isRunning   {
                Text("もう少し頑張ってね。。。")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
            }
            if firstTime{
                Button(action:{
                    firstTime = false
                    timer.start()
                }){
                    Text("開始")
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
            }
            if timer.testButton{
                Button(action:{
                    
                }){
                    Text("君への目的")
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
            }
            
        }
        
        .navigationBarBackButtonHidden()
    }
    
}

//#Preview {
//    CircularTimerView()
//}
