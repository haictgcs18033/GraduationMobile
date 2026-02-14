//
//  ContentView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/10/25.
//

import SwiftUI
import FirebaseAuth
struct ContentView: View {
    
    
    @State private var tabShapePosition: CGPoint = .zero
    init(){
        //        Hiding Tab bar due to swift ui 16 bug
        UITabBar.appearance().isHidden = true
    }
    //    ContentViewModel will use userSession to decide which page will be rendered
    @StateObject var vm = ContentViewModel()
    @EnvironmentObject var appState:AppState
    private func handlePendingNavigation() {
        guard appState.isAppReady else { return }
        guard appState.pendingNavigation == "streak" else { return }
        
        // 🔥 delay nhẹ để SwiftUI ổn định
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            appState.navigateToStreak = true
            appState.pendingNavigation = nil
        }
    }
    @StateObject var auth = AuthService.shared
    var body: some View {
        Group {
            if auth.isLoading {
                ProgressView()
            }else{
                if vm.userSession == nil {
                    LoginView()
                } else if let user = vm.user {
                    if user.hasSetupProfile && appState.currentStep == "done" {
                        MainTabView()
                    } else {
                        AchievementPickerView()
                    }
                } else {
                    Button(action:{
                        try? Auth.auth().signOut()
                    }){
                        Text("Hello")
                    }
                   
                    
                }
            }
            
        }
        .sheet(isPresented: $appState.navigateToStreak) {
            if vm.userSession != nil{
                StreakView()
                    .presentationDetents([.height(300)])
            }
            
        }
        
        .onAppear{
            print("Checkingg \(vm.hasSetupProfile)")
            appState.isAppReady = true
            handlePendingNavigation()
           
        }
        .onChange(of: appState.pendingNavigation) { _ in
            handlePendingNavigation()
        }
        
        
        
    }
    //        Custom Tab bar
    //        With More Easy customization
    
}
struct MainTabView:View{
    //    @State private var activeTab:Tab = .practice
    //    For smooth Shape sliding effect, we're going to use Matched Geometry Effect
    @Namespace private var animation
    @EnvironmentObject var vm:AppState
    var body: some View{
        VStack{
            TabView(selection: $vm.activeTab){
                PracticePage()
                    .tag(Tab.practice)
                //            Hiding native nav bar
                
                ChallengePage()
                    .tag(Tab.challenge)
                
                StatisticPage()
                    .tag(Tab.statistic)
                
                CommunityPageSport()
                    .tag(Tab.comunity)
                
                ProfilePage()
                    .tag(Tab.profile)
                
                
            }
            CustomTabBar()
            
            
            
        }
    }
    @ViewBuilder
    func CustomTabBar(_ tint : Color = Color(hex: "F16A23"), _ inActiveTint: Color = Color(hex: "F16A23") ) -> some View {
        //        Moving all the remaining Tab Item's to the bottom
        HStack(alignment: .bottom,spacing : 0){
            ForEach(Tab.allCases,id:\.rawValue){
                TabItem(
                    tint: tint,
                    inActiveTint: inActiveTint,
                    tab: $0,
                    animation: animation,
                    activeTab: $vm.activeTab
                )
            }
        }
        .padding(.horizontal,15)
        .padding(.vertical,5)
        
        //        Adding Animation
        .animation(.interactiveSpring(response: 0.6,dampingFraction: 0.7,blendDuration: 0.7), value: vm.activeTab)
    }
}
//Tab bar Item
struct TabItem:View {
    var tint:Color
    var inActiveTint: Color
    var tab : Tab
    var animation: Namespace.ID
    @Binding var activeTab : Tab
    //    @Binding var position: CGPoint
    
    var body : some View{
        VStack(spacing:5){
            Image(systemName: tab.systemImage)
                .font(.title2)
                .foregroundColor(activeTab == tab ? .white : inActiveTint)
            //            Increasing Size for active tab
                .frame(width: activeTab == tab ? 58 : 35,height: activeTab == tab ? 58 : 35)
                .background{
                    if activeTab == tab{
                        Circle()
                            .fill(tint.gradient)
                            .matchedGeometryEffect(id: "ACTIVETAB", in: animation)
                    }
                }
            Text(tab.rawValue)
                .font(.caption)
                .foregroundColor(activeTab == tab ? tint : .gray)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        
        .onTapGesture {
            activeTab = tab
            
        }
    }
}



#Preview {
    ContentView()
}
