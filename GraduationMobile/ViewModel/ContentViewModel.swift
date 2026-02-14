//
//  ContentViewModel.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/12/11.
//

import Foundation
import Firebase
import FirebaseAuth
import Combine
@MainActor
class ContentViewModel:ObservableObject{
    @Published var userSession: FirebaseAuth.User?
    @Published var signupMessage : String?
    @Published var hasSetupProfile: Bool?
    @Published var user: AppUser?
    private var cancelables = Set<AnyCancellable>()
    private var db = Firestore.firestore()
    init(){
        setupSubcribers()
    }
    private func setupSubcribers(){
        AuthService.shared.$userSession
            .receive(on: RunLoop.main)
            .sink { [weak self]  userSession in
            self?.userSession = userSession
        }.store(in: &cancelables)
        AuthService.shared.$hasSetupProfile
            .receive(on: RunLoop.main)
            .sink{ [weak self] hasSetupProfile in
            self?.hasSetupProfile = hasSetupProfile
        }.store(in: &cancelables)
        AuthService.shared.$user   
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                self?.user = user
            }
            .store(in: &cancelables)
    }
    
}
