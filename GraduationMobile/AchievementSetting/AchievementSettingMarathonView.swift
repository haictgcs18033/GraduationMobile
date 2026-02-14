//
//  AchievementSetting.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI

struct AchievementSettingMarathonView: View {
    let openAIKey = Bundle.main.infoDictionary?["OPENAI_API_KEY"] as? String ?? "Hello"
//Open AI API
    @State private var showPickerTime = false
    @State private var showPickerTimeRunning = false
//    Data to server


//    Temp data
    @State private var pickerTime = ""
    @State private var pickerTimeRunning =  60
    @State private var count =  2
    @State private var showPickerCount = false
//========END=====
    @Environment(\.dismiss) var dismiss
    let optionTime: [String] = (1...24).map { hour in
        String(format: "%02d:00", hour)
    }
    @State private var month = "1月"
    let monthsJapanese = (1...12).map { "\($0)月" }
    @State private var year = "1年"
    @State private var yearJapan = (1...3).map{"\($0)年"}
    //    Checkbox
   
    @State private var canNavigate = false
    @State var runningFrequency : [String] = []
    @StateObject var vm = ScheduleViewModel()
    @EnvironmentObject var appState: AppState
    var body: some View {
        VStack(alignment:.leading){
            Text("ランニング時間設定しましょう")
                .font(.system(size: 20))
                .fontWeight(.bold)
                .padding(.bottom,20)
        
            VStack(alignment: .leading){
                Text("週のランニング頻度")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .padding(.bottom,10)
                HStack {
                    Text("\(appState.countSessionMarathon)回")
                    Spacer()
                    Image(systemName: "arrow.down.circle.fill")
                    
                }
                .padding()
                .frame(maxWidth: .infinity)
                .foregroundColor(Color.black)
                .background(Color.white)
                .cornerRadius(8)
                .overlay {
                    RoundedRectangle(cornerRadius: 8).stroke(Color.gray,lineWidth: 1)
                }
                .padding(.bottom,20)
                .onTapGesture {
                    showPickerCount = true
                }
                .sheet(isPresented: $showPickerCount) {
                    VStack {
                        HStack{
                            Spacer()
                            Button("確定") {
                                appState.countSessionMarathon = count
                                showPickerCount = false
                            }
                        }
                        Picker("選択", selection: $count) {
                            ForEach(2...7, id: \.self) { count in
                                Text("\(count)回").tag(count)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    .padding()
                    .presentationDetents([.height(300)])
                }
                .padding(.bottom,10)
            }
            .padding(.bottom,20)
            
            
            VStack(alignment:.leading){
                Text("一回あたりのランニング時間(分)")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                HStack {
                    Text("\(appState.timeRunningMarathon)分")
                    Spacer()
                    Image(systemName: "arrow.down.circle.fill")
                    
                }
                .padding()
                .frame(maxWidth: .infinity)
                .foregroundColor(Color.black)
                .background(Color.white)
                .cornerRadius(8)
                .overlay {
                    RoundedRectangle(cornerRadius: 8).stroke(Color.gray,lineWidth: 1)
                }
                .onTapGesture {
                    showPickerTimeRunning = true
                }
                .sheet(isPresented: $showPickerTimeRunning) {
                    TimeRunningPickerMarathon(pickerTimeRunning: $pickerTimeRunning, showPickerTimeRunning: $showPickerTimeRunning, timeRunning: $appState.timeRunningMarathon)
                }
                .padding(.bottom,20)
            }
            Button {
                if appState.validateAchievementMarathon() {
                    canNavigate = true
                }
            } label: {
                Text("登録")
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

            NavigationLink(
                destination: PracticeScheduleView(),
                isActive: $canNavigate
            ) {
                EmptyView()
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
        .alert("\(appState.errorAchievementMarathon ?? "")", isPresented: $appState.showError) {
            Button("OK", role: .cancel) {
                appState.showError = false
            }
        }
        .padding()
        .navigationBarBackButtonHidden()
       
        
    }
}
struct TimeRunningPickerMarathon: View {
    @Binding var pickerTimeRunning: Int
    @Binding var showPickerTimeRunning: Bool
    @Binding var timeRunning: Int

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button("確定") {
                    timeRunning = pickerTimeRunning
                    showPickerTimeRunning = false
                }
            }
            Picker("選択", selection: $pickerTimeRunning) {
                ForEach(60...120, id: \.self) { time in
                    Text("\(time)分").tag(time)
                }
            }
            .pickerStyle(.wheel)
        }
        .padding()
        .presentationDetents([.height(300)])
    }
}
#Preview {
    AchievementSettingView()
}
#Preview {
    AchievementSettingView()
}
