//
//  AchievementPickerView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/13.
//

import SwiftUI

struct AchievementPickerView: View {
    @Environment(\.dismiss) var dismiss
    let options = ["ダイエット", "マラソン"]
    @State private var showPicker = false
    @EnvironmentObject var vm : AppState
    @State private var navigateNext = false
    @StateObject var userStatus  = AuthService()
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading){
                Text("何を改善したいか教えてください")
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .padding(.bottom,20)
                HStack {
                    Text(vm.selectedOption)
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
                    showPicker = true
                }
                .sheet(isPresented: $showPicker) {
                    VStack {
                        HStack{
                            Spacer()
                            Button("確定") {
                                vm.selectedOption = vm.pickerValue
                                showPicker = false
                            }
                        }
                        Picker("選択", selection: $vm.pickerValue) {
                            Text("ダイエット").tag("ダイエット")
                            Text("マラソン").tag("マラソン")
                        }
                        .pickerStyle(.wheel)
                    }
                    .padding()
                    .presentationDetents([.height(300)])
                }
                .padding(.bottom,20)
                // NavigationLink isActive
                if vm.selectedOption == "ダイエット" {
                    NavigationLink(destination: UserInforView(), isActive: $navigateNext) { EmptyView() }
                } else if vm.selectedOption == "マラソン" {
                    NavigationLink(destination: UserInfoViewMarathon(), isActive: $navigateNext) { EmptyView() }
                }
                
                Button(action: {
                    if !vm.selectedOption.isEmpty {
                        navigateNext = true
                    }
                }) {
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
                        .padding(.bottom,20)
                }
                .disabled(vm.selectedOption.isEmpty)
                if userStatus.hasSetupProfile {
                    Button(action:{
                        vm.currentStep = "done"
                        dismiss()
                    }){
                        Text("閉じる")
                            .frame(width: UIScreen.main.bounds.width - 30 , height: 50)
                            .background(Color.red)
                            .foregroundColor(Color.white)
                            .fontWeight(.bold)
                            .cornerRadius(10)
                    }
                }
                
                if vm.selectedOption == "マラソン"{
                    Text("現在の体力を正確に測定するため、12分以内で、無理のないペースで走っていただきます。この結果に基づき、あなたに最適なランニングスケジュールを自動で作成します。")
                        .font(.system(size: 15))
                }
            }
            .padding()
            .onAppear{
                print(vm.selectedOption)
              
                print("Hellow World \(userStatus.hasSetupProfile)")
            }
        }
        .navigationBarBackButtonHidden()
        
    }
}

#Preview {
    AchievementPickerView()
}
