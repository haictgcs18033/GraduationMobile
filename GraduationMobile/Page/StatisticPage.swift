//
//  StatisticPage.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/19.
//

import SwiftUI


struct StatisticPage: View {
    @StateObject private var viewModel = RunRecordViewModel()
    var body: some View {
        NavigationStack{
           
            VStack{
                HeaderView()
                ScrollView{
                    VStack(spacing: 16) {
                        // Dòng 1
                        HStack(spacing: 16) {
                            statCard(
                                title: "最長距離",
                                value: String(format: "%.1f", viewModel.userData?.maxDisTance ?? 0),
                                unit: "KM",
                                icon: "figure.run",
                                accentColor: "00D287"
                            )
                            
                            statCard(
                                title: "最長ストリーク",
                                value: "\(viewModel.userData?.maxStreak ?? 0)",
                                unit: "日",
                                icon: "flame.fill",
                                accentColor: "FF4500"
                            )
                        }
                        
                        // Dòng 2
                        HStack(spacing: 16) {
                            // THỬ THÁCH CÁ NHÂN
                            statCard(
                                title: "個人チャレンジ", // Đổi tên cho rõ nghĩa
                                value: "\(viewModel.userData?.individual ?? 0)",
                                unit: "回達成",
                                icon: "person.fill",
                                accentColor: "23B7F1" // Màu Xanh
                            )
                            
                            // THỬ THÁCH CỘNG ĐỒNG
                            statCard(
                                title: "コミュニティチャレンジ",
                                value: "\(viewModel.userData?.community ?? 0)",
                                unit: "回達成",
                                icon: "person.3.fill",
                                accentColor: "F16A23" // Màu Cam
                            )
                        }
                    }
                   
                    .padding()
                    VStack(spacing: 12) {
                        // MARK: - Header của Card
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "figure.walk.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(Color(hex: "F16A23"))
                                
                                Text("今週の歩数") // Bước chân tuần này
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundColor(.black)
                            }
                            
                            Spacer()
                            
                            // Nút chi tiết thiết kế kiểu Tag
                            NavigationLink(destination: ChartSportPage()) {
                                HStack(spacing: 4) {
                                    Text("詳細")
                                    Image(systemName: "chevron.right")
                                }
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(hex: "F16A23").opacity(0.1))
                                .foregroundColor(Color(hex: "F16A23"))
                                .cornerRadius(20)
                            }
                        }
                        
                        Spacer(minLength: 0)
                        
                        // MARK: - Nội dung chính (Số bước)
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(viewModel.userData?.weekMaxStep ?? 0)")
                                    .font(.system(size: 42, weight: .black, design: .monospaced))
                                    .foregroundColor(Color(hex: "F16A23"))
                            }
                            
                            Spacer()
                            
                            // Biểu đồ nhỏ hoặc Icon trang trí
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color(hex: "F16A23").opacity(0.6), Color(hex: "F16A23").opacity(0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                    }
                    .padding(20)
                    .frame(width: UIScreen.main.bounds.width - 32, height: 150)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: 10)
                    )
                    VStack(spacing: 16) {
                        // MARK: - Header
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: "flame.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color(hex: "F16A23"))
                                
                                Text("今週のストリーク")
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundColor(.black)
                            }
                            Spacer()
                            
                            // Hiển thị tổng số ngày streak trong tuần này
                            Text("\(viewModel.weeklyData.filter{$0.steps > 0}.count)/7日")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(10)
                        }
                        
                        Spacer(minLength: 0)
                        
                        // MARK: - Weekly Dots
                        HStack(spacing: 0) {
                            ForEach(viewModel.weeklyData) { item in
                                let isToday = Calendar.current.isDateInToday(item.date)
                                let hasSteps = item.steps > 0
                                
                                VStack(spacing: 10) {
                                    // Thứ trong tuần
                                    Text(item.label)
                                        .font(.system(size: 12, weight: isToday ? .black : .bold))
                                        .foregroundColor(isToday ? Color(hex: "F16A23") : .gray)
                                    
                                    // Chỉ báo trạng thái (Circle/Icon)
                                    ZStack {
                                        Circle()
                                            .frame(width: 36, height: 36)
                                            .foregroundColor(hasSteps ? Color(hex: "F16A23").opacity(0.15) : Color.gray.opacity(0.08))
                                        
                                        if hasSteps {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 24))
                                                .foregroundColor(Color(hex: "F16A23"))
                                                .transition(.scale)
                                        } else {
                                            Circle()
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                                .frame(width: 12, height: 12)
                                        }
                                    }
                                    .overlay(
                                        // Highlight nếu là ngày hôm nay
                                        Circle()
                                            .stroke(isToday ? Color(hex: "F16A23") : Color.clear, lineWidth: 2)
                                            .frame(width: 44, height: 44)
                                    )
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(18)
                    .frame(width: UIScreen.main.bounds.width - 32, height: 150)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
                    )
                    Spacer()
                }
              
            }
            .onAppear{
                Task{
                    try await  viewModel.fetchUserData()
                    try await viewModel.fetchWeeklySteps()
                    print("Checking \(viewModel.weeklyData)")
                
                }
            }
           
            
           
        }
       
       
    }
    private func statCard(title: String, value: String, unit: String, icon: String, accentColor: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: Icon + Badge loại thử thách
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: accentColor))
                    .frame(width: 26, height: 26)
                    .background(Color(hex: accentColor).opacity(0.15))
                    .clipShape(Circle())
                
                Text(title)
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(Color(hex: accentColor))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: accentColor).opacity(0.08))
                    .cornerRadius(6)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 28, weight: .black, design: .monospaced))
                    .foregroundColor(.black)
                
                HStack(spacing: 4) {
                    // Thêm icon nhỏ thể hiện trạng thái
                    Image(systemName:  "medal.fill")
                        .font(.system(size: 10))
                    Text(unit)
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color(hex: accentColor).opacity(0.1), radius: 8, x: 0, y: 4)
        )
        // Thêm một đường gạch màu ở dưới đáy để phân biệt rõ hơn
        .overlay(
            Rectangle()
                .fill(Color(hex: accentColor))
                .frame(height: 4)
                .cornerRadius(2),
            alignment: .bottom
        )
    }
    
}

#Preview {
    StatisticPage()
}
