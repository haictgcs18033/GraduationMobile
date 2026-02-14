//
//  ManagerStore.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/10/25.
//

import Foundation
import SwiftUI
import AVFoundation
import Combine

class ManagerStore : ObservableObject{
       @Published var remainingSeconds: Int
       @Published var isRunning: Bool = false

       private var totalSeconds: Int
       private var timerCancellable: AnyCancellable?
       private let synthesizer = AVSpeechSynthesizer()
       
       init(totalSeconds: Int) {
           self.totalSeconds = totalSeconds
           self.remainingSeconds = totalSeconds
       }
       
       func start() {
           guard !isRunning else { return }
           isRunning = true
           scheduleTimer()
           // Optional: initial encouragement
           speak("さあ、始めましょう！")
       }
       
       func pause() {
           isRunning = false
           timerCancellable?.cancel()
           synthesizer.pauseSpeaking(at: .immediate)
       }
       
       func resume() {
           guard !isRunning else { return }
           isRunning = true
           // resume speech if paused
           if synthesizer.isPaused {
               synthesizer.continueSpeaking()
           }
           scheduleTimer()
       }
       
       func stop() {
           isRunning = false
           timerCancellable?.cancel()
           remainingSeconds = totalSeconds
           synthesizer.stopSpeaking(at: .immediate)
       }
       
       private func scheduleTimer() {
           // Use Combine timer to tick every second
           timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
               .autoconnect()
               .sink { [weak self] _ in
                   guard let self = self else { return }
                   self.tick()
               }
       }
       
       private func tick() {
           guard remainingSeconds > 0 else {
               finish()
               return
           }
           remainingSeconds -= 1
           
           // Announcement logic:
           // - Announce when 30 seconds remaining
           // - You can add more thresholds
           if remainingSeconds == 30 {
               speakWithHaptic("あと30秒です！")
           } else if remainingSeconds == 10 {
               speakWithHaptic("あと10秒です！")
           } else if remainingSeconds <= 3 && remainingSeconds > 0 {
               // countdown short beep voice
               speak("\(remainingSeconds)")
           }
       }
       
       private func finish() {
           timerCancellable?.cancel()
           isRunning = false
           speakWithHaptic("完成。素晴らしい!")
       }
       
       // Speak Vietnamese text
       func speak(_ text: String) {
           let utterance = AVSpeechUtterance(string: text)
           // Vietnamese voice
           utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP") ?? AVSpeechSynthesisVoice(language: "en-US")
           utterance.rate = 0.5 // tốc độ, điều chỉnh nếu cần
           utterance.pitchMultiplier = 1.0
           synthesizer.speak(utterance)
       }
       
       private func speakWithHaptic(_ text: String) {
           // Haptic
           let generator = UINotificationFeedbackGenerator()
           generator.prepare()
           generator.notificationOccurred(.success)
           // Speak
           speak(text)
       }
}
