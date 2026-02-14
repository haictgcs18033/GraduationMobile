//
//  Tab.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import Foundation

enum Tab: String, CaseIterable{
    case practice = "練習"
    case challenge = "チャレンジ"
    case statistic = "統計"
    case comunity = "活動"
    case profile = "プロフィル"
   
    var systemImage: String{
        switch self {
        case .practice:
            return "figure.run"
        case .challenge:
            return "flag.fill"
        case .statistic:
            return "pencil.line"
        case .comunity:
            return "person.3"
        case .profile :
            return "person.fill"
       
        }
    }
    var index : Int{
        return Tab.allCases.firstIndex(of: self) ?? 0
    }
}
