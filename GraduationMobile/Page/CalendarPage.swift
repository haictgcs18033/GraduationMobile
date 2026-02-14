import SwiftUI

// MARK: - 1. Model
struct DayStep: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Int
}

// MARK: - 2. Extension Date
extension Date {
    func toYMD() -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "Asia/Tokyo")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: self)
    }
}

// MARK: - 3. Main View
struct CalendarPage: View {
    @StateObject var vm = RunRecordViewModel()
    @State private var selectedDay: DayStep?
    @Environment(\.dismiss) var dismiss
    
    // Logic tính toán ngày trong tháng
    var currentMonthDate: Date {
        var comp = DateComponents()
        comp.year = vm.selectedYear
        comp.month = vm.selectedMonth
        comp.day = 1
        return Calendar.current.date(from: comp)!
    }
    
    var dates: [Date] {
        Self.daysInMonth(for: currentMonthDate)
    }
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)
    
    // Formatters
    let jpWeekFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "EEE"
        return f
    }()
    
    let jpDayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "d"
        return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            // Header tùy chỉnh
            customNavBar
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    
                    // Bộ chọn Năm / Tháng
                    HStack(spacing: 12) {
                        Menu {
                            ForEach(vm.years, id: \.self) { year in
                                Button("\(String(year))年") { vm.selectedYear = year }
                            }
                        } label: {
                            dropdownLabel(text: "\(vm.selectedYear)年")
                        }
                        
                        Menu {
                            ForEach(vm.months, id: \.self) { month in
                                Button("\(month)月") { vm.selectedMonth = month }
                            }
                        } label: {
                            dropdownLabel(text: "\(vm.selectedMonth)月")
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    // Bảng lịch (Card)
                    VStack(spacing: 20) {
                        // Tên các thứ trong tuần
                        HStack {
                            ForEach(0..<7) { i in
                                Text(jpWeekFormatter.shortWeekdaySymbols[i])
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(i == 0 ? .red : (i == 6 ? .blue : .gray))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        
                        // Lưới các ngày
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(dates.indices, id: \.self) { index in
                                let date = dates[index]
                                
                                if date == .distantPast {
                                    Color.clear.frame(height: 55)
                                } else {
                                    let key = date.toYMD()
                                    let steps = vm.stepsByDate[key] ?? 0
                                    let isToday = Calendar.current.isDateInToday(date)
                                    
                                    dayCell(day: jpDayFormatter.string(from: date),
                                            steps: steps,
                                            isToday: isToday)
                                    .onTapGesture {
                                        selectedDay = DayStep(date: date, steps: steps)
                                    }
                                }
                            }
                        }
                    }
                    .padding(15)
                    .background(Color(.systemBackground))
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    
                    // Phần thống kê tổng quát cuối trang
                    summarySection
                }
                .padding(.vertical)
            }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .onAppear {
            Task { await vm.fetchHistorySteps() }
        }
        .sheet(item: $selectedDay) { day in
            StepDetailSheet(date: day.date, steps: day.steps)
        }
    }
}

// MARK: - 4. Các thành phần giao diện bổ trợ (UI Components)
extension CalendarPage {
    
    static func daysInMonth(for date: Date) -> [Date] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        guard let monthInterval = calendar.dateInterval(of: .month, for: date) else { return [] }
        var dates: [Date] = []
        let startDate = monthInterval.start
        let endDate = monthInterval.end
        let startWeekday = calendar.component(.weekday, from: startDate)
        for _ in 1..<startWeekday { dates.append(.distantPast) }
        var current = startDate
        while current < endDate {
            dates.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }
        return dates
    }
    
    private var customNavBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 38, height: 38)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 2)
            }
            Spacer()
            Text("トレーニング履歴")
                .font(.system(size: 18, weight: .black))
            Spacer()
            Circle().fill(Color.clear).frame(width: 38)
        }
        .padding()
    }
    
    private func dropdownLabel(text: String) -> some View {
        HStack {
            Text(text).font(.system(size: 14, weight: .black))
            Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(Color(hex: "F16A23")).foregroundColor(.white).cornerRadius(10)
    }
    
    private func dayCell(day: String, steps: Int, isToday: Bool) -> some View {
        VStack(spacing: 4) {
            Text(day)
                .font(.system(size: 15, weight: isToday ? .black : .bold))
                .foregroundColor(isToday ? .white : .primary)
            
            ZStack {
                Circle()
                    .fill(steps > 0 ? Color(hex: "23B7F1").opacity(0.15) : Color.clear)
                    .frame(width: 26, height: 26)
                
                if steps > 10000 {
                    Image(systemName: "flame.fill").font(.system(size: 10)).foregroundColor(Color(hex: "F16A23"))
                } else if steps > 0 {
                    Image(systemName: "figure.walk").font(.system(size: 10)).foregroundColor(Color(hex: "23B7F1"))
                }
            }
        }
        .frame(height: 55).frame(maxWidth: .infinity)
        .background(isToday ? Color(hex: "F16A23") : Color.clear).cornerRadius(12)
    }
    
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今月のパフォーマンス")
                .font(.system(size: 16, weight: .black))
                .padding(.horizontal)
            
            HStack(spacing: 15) {
                summaryBox(title: "合計歩数", value: "\(vm.stepsByDate.values.reduce(0, +))", unit: "歩", color: "23B7F1")
                summaryBox(title: "達成日", value: "\(vm.stepsByDate.values.filter{$0 >= 10000}.count)", unit: "日", color: "F16A23")
            }
            .padding(.horizontal)
        }
    }
    
    private func summaryBox(title: String, value: String, unit: String, color: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 11, weight: .bold)).foregroundColor(.gray)
            HStack(alignment: .bottom, spacing: 2) {
                Text(value).font(.system(size: 20, weight: .black, design: .monospaced)).foregroundColor(Color(hex: color))
                Text(unit).font(.system(size: 10, weight: .bold)).foregroundColor(.gray).padding(.bottom, 2)
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground)).cornerRadius(16)
    }
}

// MARK: - 5. Chi tiết ngày (Sheet)
struct StepDetailSheet: View {
    let date: Date
    let steps: Int
    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年MM月dd日（EEE）"
        return f
    }()

    var body: some View {
        VStack(spacing: 25) {
            Capsule().frame(width: 40, height: 5).foregroundColor(.gray.opacity(0.3)).padding(.top, 12)
            
            VStack(spacing: 8) {
                Text("ACTIVITY DETAIL").font(.system(size: 12, weight: .black)).foregroundColor(.gray)
                Text(formatter.string(from: date)).font(.system(size: 18, weight: .bold))
            }

            ZStack {
                Circle().stroke(Color.gray.opacity(0.1), lineWidth: 20)
                Circle()
                    .trim(from: 0, to: min(CGFloat(steps) / 10000, 1.0))
                    .stroke(LinearGradient(colors: [Color(hex: "23B7F1"), Color(hex: "F16A23")], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 0) {
                    Text("\(steps)").font(.system(size: 48, weight: .black, design: .monospaced))
                    Text("STEPS").font(.system(size: 16, weight: .black)).foregroundColor(.gray)
                }
            }
            .frame(width: 220, height: 220)
            
            HStack(spacing: 40) {
                VStack {
                    Text("距離").font(.caption).bold().foregroundColor(.gray)
                    Text(String(format: "%.1f km", Double(steps) * 0.0007)).font(.title3).bold()
                }
                VStack {
                    Text("消費").font(.caption).bold().foregroundColor(.gray)
                    Text("\(steps / 25) kcal").font(.title3).bold()
                }
            }
            Spacer()
        }
        .padding().presentationDetents([.medium])
    }
}

// MARK: - 6. Preview
#Preview {
    CalendarPage()
}
