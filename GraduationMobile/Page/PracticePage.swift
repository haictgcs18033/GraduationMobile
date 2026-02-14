

import SwiftUI
import Firebase
import FirebaseAuth

struct PracticePage: View {
    @State private var showSheet = false
    @State private var navigateToNext = false
    @State private var selectedOption = "連続"
    let options = ["連続", "休憩"]
    
    @StateObject private var authVm = ContentViewModel()
    @StateObject private var vm = UserViewModel()
    @StateObject var vmWeather = WeatherViewModel()
    @EnvironmentObject var vmStatus : AppState
    let weeklyData: [StepCount]  // Mảng StepCount với date thật
    let weeklySteps: [[String: Any]] // Dạng lưu Firebase, giữ label
    
    
    init() {
        let labels = ["日", "月", "火", "水", "木", "金", "土"]
              let calendar = Calendar(identifier: .gregorian)

              // Chủ nhật tuần hiện tại
              let sunday = calendar.date(
                  from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
              )!

              // Formatter ngày để lưu Firebase
              let formatter = DateFormatter()
              formatter.dateFormat = "yyyy-MM-dd"

              // Tạo weeklyData có date thật
              self.weeklyData = labels.enumerated().map { index, label in
                  let date = calendar.date(byAdding: .day, value: index, to: sunday)!
                  return StepCount(label: label, steps: 0, date: date)
              }

              // Tạo array lưu Firebase, giữ cả label + date + steps
              self.weeklySteps = weeklyData.map { step in
                  [
                      "label": step.label,
                      "date": formatter.string(from: step.date),
                      "steps": step.steps
                  ]
              }
    }
    func saveWeekyStep() async throws{
        guard let userId = Auth.auth().currentUser?.uid else{
            return
        }
        let db = Firestore.firestore()
        let ref = db.collection("users").document(userId)
        
        let snapshot = try await ref.getDocument()
        print("Checking :\(weeklySteps)")
        // 🔍 Nếu đã có weeklyPlan → KHÔNG làm gì
        if let data = snapshot.data(),
           data["weeklySteps"] != nil {
            print("weeklyPlan already exists → skip saving weeklySteps")
            return
        }else{
            // ✅ Chỉ chạy khi weeklyPlan chưa tồn tại
            try await ref.setData(
                ["weeklySteps": weeklySteps],
                merge: true
            )
        }
    }
    func saveMaxStep() async throws{
        guard let userId = Auth.auth().currentUser?.uid else{
            return
        }
        let db = Firestore.firestore()
        let ref = db.collection("users").document(userId)
        let snapshot = try await ref.getDocument()
        if let data = snapshot.data(),data["weekMaxStep"] != nil{
            return
        }else{
            try await  ref.setData(
                ["weekMaxStep":0], merge:true
            )
        }
       
    }
    func formatSession(_ text: String) -> String {
        text
            .replacingOccurrences(of: "):", with: "):\n")
            .replacingOccurrences(of: "ウォームアップ", with: "\n\n > ウォームアップ")
            .replacingOccurrences(of: "メインラン", with: "\n\n > メインラン")
            .replacingOccurrences(of: "クールダウン", with: "\n\n > クールダウン")
           
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    var body: some View {
        NavigationStack{
            VStack{
                HeaderView()
                VStack{
//                    Button(action:{
//                        Task{
//                            
//                            try await vmWeather.checkWeatherAndNotify()
//                        }
//                        
//                    }){
//                        Text("Checking")
//                    }
                   
                    HStack(spacing: 12) {

                        // 🏁 Title
                        Text("今週の目標")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "0A2A43")) // xanh navy

                        Spacer()

                        // 🔁 Reset button
                        Button(action: {
                            vmStatus.currentStep = "pending"
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.counterclockwise")
                                Text("目標再設定")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(height: 42)
                            .padding(.horizontal, 14)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "FF8A3D")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: Color(hex: "F16A23").opacity(0.35),
                                    radius: 6, y: 4)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 32)
                    //                    Practice Mission
                  
                    ScrollView{
                        VStack(spacing:20){
                            if let practicePlan = vm.practicePlan,let firstPlan = practicePlan.first {
                                let exp = firstPlan.exp ?? 0
                                if practicePlan.count > 0{
                                    let sessions = firstPlan.sessions
                                    if sessions.count > 0{
                                        ForEach( sessions.indices, id: \.self) { index in
                                            let session = firstPlan.sessions[index]
                                            VStack(spacing: 14) {

                                                // 🏷 Session text
                                                Text(formatSession(session))
                                                    .font(.system(size: 17, weight: .semibold))
                                                    .foregroundColor(Color(hex: "0A2A43")) // xanh navy
                                                    .frame(maxWidth: .infinity, alignment: .leading)

                                                // 🔘 Action
                                                HStack {
                                                    Spacer()

                                                    Button {
                                                        showSheet = true
                                                        vmStatus.sessionRun = session
                                                        vmStatus.challengeIndex = index
                                                    } label: {
                                                        HStack(spacing: 6) {
                                                            Image(systemName: "play.fill")
                                                            Text("チャレンジ")
                                                        }
                                                        .font(.system(size: 15, weight: .bold))
                                                    }
                                                    .frame(width: 130, height: 44)
                                                    .background(Color(hex: "F16A23"))
                                                    .foregroundColor(.white)
                                                    .cornerRadius(12)
                                                    .shadow(color: Color(hex: "F16A23").opacity(0.35),
                                                            radius: 6, y: 4)
                                                }
                                            }
                                            .padding(16)
                                            .background(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .fill(Color.white)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [
                                                                Color(hex: "F16A23"), // cam
                                                                Color(hex: "1DA1F2")  // xanh
                                                            ],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        ),
                                                        lineWidth: 1.8
                                                    )
                                            )
                                            .shadow(color: Color.black.opacity(0.06),
                                                    radius: 10, y: 6)

                                        }
                                    }else{
                                        Text("今週の目標がクリアしました")
                                    }
                                }
                                else{
                                    Text("今週のトレーニングプログラムをすべて完了しました！")
                                }
                                
                                
                            }
                            
                            
                        }
                        .padding()
                        
                    }
                    .sheet(isPresented: $showSheet) {
                        SheetView(
                            selectedOption: $selectedOption,
                            options: options,
                            showSheet: $showSheet,
                            navigateToNext:$navigateToNext
                        )
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                    }
                    .navigationDestination(isPresented: $navigateToNext) {
                        if selectedOption == "連続"{
                            PaceCountingView()
                        }else{
                            PaceCountingWithRestView()
                        }
                        
                       
                    }
                    
                    
                    
                }
                
                Spacer()
            }
            .onAppear{
                vmStatus.isChallengeRunning = false
                Task{
                    guard let userId = authVm.userSession?.uid else{
                        return
                    }
                    
                    try await vm.fetchPlan(uid: userId)
                    try await saveWeekyStep()
                    try await saveMaxStep()
                    try await vmWeather.checkWeatherAndNotify()
                }
                
            }
            .onChange(of: vm.practicePlan) {  newValue in
                             print("Practice : \(vm.practicePlan) ")
            }
        }
        
        
        
        
    }
}
struct SheetView: View {
    @Binding var selectedOption: String
    var options: [String]
    @Binding var showSheet: Bool
    @Binding var navigateToNext: Bool
    
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(spacing: 24) {
            // Thanh kéo nhỏ (Handle)
           

            Text("モードを選択")
                .font(.system(size: 20, weight: .black))
                .padding(.top,30)
            
            // MARK: - Custom Dropdown Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("走行モード")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.gray)
                    .padding(.leading, 4)
                    
                HStack {
                    Image(systemName: selectedOption == "連続" ? "figure.run" : "figure.walk.circle")
                        .foregroundColor(Color(hex: "F16A23"))
                    
                    Picker("Choose", selection: $selectedOption) {
                        ForEach(options, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .accentColor(.black) // Màu chữ hiển thị của Picker
                    
                    Spacer()
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
            }
            .padding(.horizontal)

            // MARK: - Instruction Box (Thẻ hướng dẫn)
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("走行ルール")
                        .font(.system(size: 16, weight: .bold))
                }
                
                Text(selectedOption == "連続" ?
                     "2分以上立ち止まると「未達成」となります。最後まで止まらずに走り抜けてください！" :
                     "30分走行後、5分間の休憩を取ってください。休憩終了後の2分以上の停止は失敗とみなされます。")
                    .font(.system(size: 15, weight: .medium))
                    .lineSpacing(4)
                    .foregroundColor(.black.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                    
                // Thêm một Badge nhỏ để nhấn mạnh
                HStack {
                    Spacer()
                    Text(selectedOption == "連続" ? "ノンストップ形式" : "インターバル形式")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: "F16A23").opacity(0.1))
                        .foregroundColor(Color(hex: "F16A23"))
                        .cornerRadius(8)
                }
            }
            .padding(20)
            .background(Color.orange.opacity(0.05))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.orange.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal)

            // MARK: - OK Button
            Button(action: {
                showSheet = false
                navigateToNext = true
            }) {
                Text("チャレンジ開始")
                    .font(.system(size: 18, weight: .black))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(colors: [Color(hex: "F16A23"), Color(hex: "FF8C42")], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)
                    .shadow(color: Color(hex: "F16A23").opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal)
            .padding(.bottom, 30)
        }
        
    }
}

#Preview {
    PracticePage()
}
