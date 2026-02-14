//
//  PaceService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/24.
//

import Foundation
import CoreMotion
class PaceService:ObservableObject{
    private let pedometer = CMPedometer()
    @Published var steps:Int = 0
    @Published var distance: Double = 0.0
    func startCounting() {
        // Kiểm tra hỗ trợ
        guard CMPedometer.isStepCountingAvailable() else {
            print("Step counting not available")
            return
        }
       
        pedometer.startUpdates(from: Date()) { [weak self] data, error in
            guard let data = data, error == nil else { return }
            Task{@MainActor in
                PresenceService.shared.setOnlineRunning(activity: "running")
            }
            DispatchQueue.main.async {
                self?.steps = data.numberOfSteps.intValue
                self?.distance = data.distance?.doubleValue ?? 0
            }
        }
    }
    
    func stopCounting() {
        Task{@MainActor in
            PresenceService.shared.setOfflineRunning()
        }
        pedometer.stopUpdates()
    }
}
