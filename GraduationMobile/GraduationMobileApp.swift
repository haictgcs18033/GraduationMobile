//
//  GraduationMobileApp.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/10/25.
//

import SwiftUI

@main
struct GraduationMobileApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
