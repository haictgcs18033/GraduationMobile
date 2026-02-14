//
//  GraduationMobileApp.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/10/25.
//

import SwiftUI
import FirebaseCore
import Firebase
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        
        FirebaseApp.configure()
        
        UNUserNotificationCenter.current().delegate = NotificationHandler.shared
        // ✅ ĐẢM BẢO setupActions() CHẠY
        _ = NotificationService.shared
        requestNotificationPermission()
        return true
    }
    func requestNotificationPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound,.badge]) {@Sendable granted, error in
                print("Notification permission:", granted)
            }
    }
    
}
// Mark: Notification
class NotificationHandler: NSObject, UNUserNotificationCenterDelegate {
    
    static let shared = NotificationHandler()
    
    @MainActor
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        
        let navigate =
        response.notification.request.content.userInfo["navigate"] as? String
        
        guard navigate == "streak" else { return }
        await MainActor.run{
            AppState.shared.pendingNavigation = "streak"
        }
    }
    
    // 👉 ĐỂ HIỆN NOTIFICATION KHI APP ĐANG MỞ
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .sound,.list]
    }
}
//End Notification
@main
struct GraduationMobileApp: App {
    
    //    Firebase set up
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject var appState = AppState.shared
    @StateObject var userMarathonViewModel = UserMarathonViewModel()
    @StateObject var vm = RegistrationViewModel()
    @Environment(\.scenePhase) var scenePhase
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(userMarathonViewModel)
                .environmentObject(vm)
                .onAppear {
                    appState.isAppReady = true
                }
                .onChange(of: scenePhase) { phase in
                    switch phase {
                    case .active:
                        PresenceService.shared.setOnline()
                    case .background:
                        PresenceService.shared.setOffline()
                    default: break
                    }
                }
            
        }
    }
}
