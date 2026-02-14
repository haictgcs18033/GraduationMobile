//
//  AchievementSetting.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI

struct AchievementSettingView: View {
    let openAIKey = Bundle.main.infoDictionary?["OPENAI_API_KEY"] as? String ?? "Hello"
    //Open AI API
    @State private var showPickerWeight = false
    @State private var showPickerTime = false
    @State private var showPickerTimeRunning = false
    @State private var showPickerCount = false

    //    Temp data
    @State private var pickerWeight = 3
    @State private var pickerTime = 1
    @State private var pickerTimeRunning = 0
    @State private var count = 3
    //========END=====
    @Environment(\.dismiss) var dismiss
    let optionTime: [String] = (1...24).map { hour in
        String(format: "%02d:00", hour)
    }
   
    let monthsJapanese = (1...12).map { "\($0)ヶ月" }
  
    @State private var yearJapan = (1...3).map{"\($0)年"}
    @State var runningFrequency : [String] = []
    @State var canNavigate = false
    @StateObject var vm = ScheduleViewModel()
    @EnvironmentObject var appState:AppState
    var body: some View {
        
        ScrollView{
            VStack(alignment:.leading){
                Text("目標設定しましょう")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .padding(.bottom,20)
                Text("目標")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                HStack {
                    Text("\(appState.weightLost)kg")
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
                    showPickerWeight = true
                }
                .sheet(isPresented: $showPickerWeight) {
                    VStack {
                        HStack{
                            Spacer()
                            Button("確定") {
                                appState.weightLost = pickerWeight
                                showPickerWeight = false
                            }
                        }
                        Picker("選択", selection: $pickerWeight) {
                            ForEach(3...20, id: \.self) { weight in
                                Text("\(weight)Kg").tag(weight)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    .padding()
                    .presentationDetents([.height(300)])
                }
                
                
                VStack(alignment:.leading){
                    Text("目標達成までの期間")
                       
                        .font(.system(size: 20))
                        .fontWeight(.bold)
                        .padding(.bottom,10)
//                    HStack{
//                        
//                        VStack(alignment:.leading){
//                            Text("月")
//                            Picker("", selection: $appState.month) {
//                                ForEach(monthsJapanese, id: \.self) { option in
//                                    Text(option)
//                                }
//                            }
//                            .pickerStyle(.menu)
//                        }
//                        
//                        
//                    }
                    HStack {
                        Text("\(appState.month)")
                            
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
                        showPickerTime = true
                    }
                    .sheet(isPresented: $showPickerTime) {
                        VStack {
                            HStack{
                                Spacer()
                                Button("確定") {
                                    appState.month = "\(pickerTime)ヶ月"
                                    showPickerTime = false
                                }
                            }
                            Picker("選択", selection: $pickerTime) {
                                ForEach(1...12, id: \.self) { month in
                                    Text("\(month)ヶ月").tag(month)
                                }
                            }
                            .pickerStyle(.wheel)
                        }
                        .padding()
                        .presentationDetents([.height(300)])
                    }
                }
                .padding(.bottom,20)
                VStack(alignment: .leading){
                    Text("週のランニング頻度")
                        .font(.system(size: 20))
                        .fontWeight(.bold)
                        .padding(.bottom,10)
                    HStack {
                        Text("\(appState.countSession)回")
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
                                    appState.countSession = count
                                    showPickerCount = false
                                }
                            }
                            Picker("選択", selection: $count) {
                                ForEach(3...7, id: \.self) { count in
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
                        Text("\(appState.timeRunning)分")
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
                        TimeRunningPicker(pickerTimeRunning: $pickerTimeRunning, showPickerTimeRunning: $showPickerTimeRunning, timeRunning: $appState.timeRunning)
                    }
                    .padding(.bottom,20)
                }
                Button {
                    if appState.validateAchievement() {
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
            .alert("\(appState.errorAchievement ?? "")", isPresented: $appState.showError) {
                Button("OK", role: .cancel) {
                    appState.showError = false
                }
            }
            .padding()
        }
        .navigationBarBackButtonHidden()
        
        
    }
}
struct TimeRunningPicker: View {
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
                ForEach(30...120, id: \.self) { time in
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
