import SwiftUI
import FirebaseFirestore
import FirebaseAuth
struct ChangeLevelPage: View {
    // --- STATE & PROPERTIES ---
    @State private var timeRemaining = 12 * 60 // 12 phút
    @State private var isRunning = false
    @State private var vo2max: Double = 0.0
    @StateObject private var tracker = PaceService()
    @State private var newLevel:String? = nil
    // Timer
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @Environment(\.dismiss) var dismiss
    
    // Thông tin người dùng (Nên được truyền vào từ View cha hoặc lấy từ Auth/ViewModel)
    let userId: String = "CURRENT_USER_ID"
    let userGender: String = "男性" // Hoặc "女性"

    var body: some View {
        VStack(spacing: 30) {
            ScrollView{
                // --- HEADER ---
                VStack(spacing: 8) {
                    Text("レベルテスト")
                        .font(.system(size: 26, weight: .black))
                        .italic()
                        .foregroundColor(.orange)
                    
                    Text("12分間全力で走って次のレベルを測定しましょう")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)

                // --- COUNTDOWN TIMER ---
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.1), lineWidth: 20)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / (12 * 60))
                        .stroke(
                            LinearGradient(colors: [Color(hex: "06FC50"), Color(hex: "06FC50")], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 20, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1), value: timeRemaining)

                    VStack(spacing: -5) {
                        Text(timeString(time: timeRemaining))
                            .font(.system(size: 25, weight: .black, design: .monospaced))
                        
                       
                    }
                }
                .frame(width: 180, height: 180)
                .padding()

                // --- DISTANCE DISPLAY ---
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
                .padding()
                .onAppear{
                    tracker.startCounting()
                }
                .onDisappear{
                    tracker.stopCounting()
                }
                if let newLevel = newLevel {
                    HStack {
                        Text("レベル: \(newLevel)")
                            .font(.system(size: 17, weight: .black, design: .rounded))
                            .tracking(1.2)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical,20)
                    .background(
                        Capsule()
                            .fill(Color.green)
                    )
                    .foregroundColor(.white)
                }
               

                // --- CONTROL BUTTON ---
                Button(action: {
                    isRunning.toggle()
                }) {
                    HStack {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        Text(isRunning ? "ストップ" : "スタート")
                    }
                    .font(.system(size: 20, weight: .black))
                    .italic()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 70)
                    .background(isRunning ? Color.red : Color.black)
                    .cornerRadius(20)
                    .shadow(color: (isRunning ? Color.red : Color.black).opacity(0.3), radius: 10, x: 0, y: 10)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
           
        }
        .background(Color(white: 0.98).ignoresSafeArea())
        .onReceive(timer) { _ in
            if isRunning && timeRemaining > 0 {
                timeRemaining -= 1
                
                
                
                if timeRemaining == 0 {
                    isRunning = false
                    calculateAndUploadLevel()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")   // Icon tuỳ chỉnh
                        Text("戻る")                         // Text tuỳ chỉnh
                    }
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .bold))
                }
            }
        }
        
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
    // --- HELPER FUNCTIONS ---

    func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func calculateAndUploadLevel() {
        // 1. Chuyển đổi quãng đường sang Meters
        guard let distanceInMeters = Double(String(format: "%.2f", tracker.distance)) else { return }
        // 2. Tính VO2 Max: (d - 504.9) / 44.73
        let vo2 = (distanceInMeters - 504.9) / 44.73
        self.vo2max = vo2
        
        var finalLevel = "初心者"
        
        // 3. Phân loại theo công thức bạn cung cấp
        if userGender == "男性" {
            if vo2 < 52.0 {
                finalLevel = "初心者"
            } else if vo2 <= 56.0 {
                finalLevel = "中級"
            } else {
                finalLevel = "上級"
            }
        } else { // 女性
            if vo2 < 44.0 {
                finalLevel = "初心者"
            } else if vo2 <= 48.0 {
                finalLevel = "中級"
            } else {
                finalLevel = "上級"
            }
        }
        self.newLevel = finalLevel
        // 4. Cập nhật lên Firebase
        let db = Firestore.firestore()
        guard let userId = Auth.auth().currentUser?.uid else {return}
        db.collection("users").document(userId).updateData([
            "level": finalLevel,
            
        ]) { error in
            if let error = error {
                print("Update failed: \(error.localizedDescription)")
            } else {
                print("Successfully updated to: \(finalLevel)")
            }
        }
    }
}
