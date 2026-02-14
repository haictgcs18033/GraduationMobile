//
//  BirthdayView.swift
//  GraduationMobile
//
//  Created by cmStudent on 2026/01/31.
//

import SwiftUI

struct BirthdayView: View {
    @EnvironmentObject var appState:AppState
    let years = Array(1950...Calendar.current.component(.year, from: Date()))
    let months = Array(1...12)
    func daysInMonth(year: Int, month: Int) -> [Int] {
        let calendar = Calendar(identifier: .gregorian)
        var comp = DateComponents()
        comp.year = year
        comp.month = month
        
        let date = calendar.date(from: comp)!
        let range = calendar.range(of: .day, in: .month, for: date)!
        return Array(range)
    }
    var body: some View {
        HStack(spacing: 12) {
            // Năm (Màu Xanh Thể Thao)
            birthDatePicker(label: "年", selection: $appState.birthYear, range: years, color: "F16A23")
            
            // Tháng (Màu Cam Năng Lượng)
            birthDatePicker(label: "月", selection: $appState.birthMonth, range: months, color: "F16A23")
            
            // Ngày (Màu Xanh Thể Thao)
            birthDatePicker(label: "日", selection: $appState.birthDay, range: daysInMonth(year: appState.birthYear, month: appState.birthMonth), color: "F16A23")
        }
        .padding(.vertical, 8)
        .onChange(of: appState.birthMonth) { _ in
            let maxDay = daysInMonth(year: appState.birthYear, month: appState.birthMonth).last!
            if appState.birthDay > maxDay {
                appState.birthDay = maxDay
            }
            appState.calculateAge()
        }
        .onChange(of: appState.birthYear) { _ in
            let maxDay = daysInMonth(year: appState.birthYear, month: appState.birthMonth).last!
            if appState.birthDay > maxDay {
                appState.birthDay = maxDay
            }
            appState.calculateAge()
        }
        .onChange(of: appState.birthDay) { _ in
            appState.calculateAge()
        }
    }
    @ViewBuilder
    func birthDatePicker(label: String, selection: Binding<Int>, range: [Int], color: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            // Label nhỏ phía trên cho chuyên nghiệp
            Text(label)
                .font(.system(size: 12, weight: .black)) // Font cực dày kiểu thể thao
                .foregroundColor(Color(hex: color))
                .padding(.leading, 4)
            
            Picker(label, selection: selection) {
                ForEach(range, id: \.self) { value in
                    Text("\(String(value))")
                        .font(.system(size: 18, weight: .bold, design: .monospaced)) // Số dạng monospaced như đồng hồ bấm giờ
                        .tag(value)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground)) // Nền trắng hoặc đen tùy chế độ máy
                    .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: color), lineWidth: 2) // Viền dày hơn (2pt) trông sẽ khỏe khoắn hơn
            )
            .pickerStyle(.menu)
        }
    }
}

#Preview {
    BirthdayView()
}
