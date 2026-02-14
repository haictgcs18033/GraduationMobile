import SwiftUI
import Charts
enum ChartRange: String, CaseIterable, Identifiable {
    case week = "日"
    case month = "週"
    case year = "月"
    var id: String { self.rawValue }
}
struct ChartSportPage: View {
    @State private var selectedRange: ChartRange = .week
    @State private var selectedItem: String? = nil
    @StateObject private var vm = RunRecordViewModel()
    @Environment(\.dismiss) var dismiss
    let month: Int
    
    init() {
        let now = Date()
        self.month = Calendar.current.component(.month, from: now)
    }
    
    var currentData: [StepCount] {
        switch selectedRange {
        case .week: return vm.weeklyData
        case .month: return vm.monthlyData
        case .year: return vm.yearlySteps
        }
    }
    
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy/MM/dd"
        return f
    }()
    
    var body: some View {
        ZStack {
            // Nền tối nhẹ cho cảm giác cao cấp (hoặc Color.white tùy bạn)
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Navigation Bar
                customNavBar
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        pickerSection
                        
                        VStack(alignment: .leading, spacing: 16) {
                            headerSection
                            chartSection
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                        )
                        .padding(.horizontal)
                        
                        // Nút chi tiết phong cách Sporty
                        NavigationLink(destination: CalendarPage()) {
                            HStack {
                                Text("詳細データを確認")
                                Image(systemName: "arrow.right.circle.fill")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "F16A23"),
                                        Color(hex: "FF8C42")
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .fontWeight(.bold)
                            .cornerRadius(14)
                            .shadow(color: Color(hex: "F16A23").opacity(0.4), radius: 6, y: 4)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden()
        .onAppear {
            Task {
                await vm.fetchWeeklySteps()
                await vm.fetchMonthlySteps()
                await vm.fetchYearlyStep()
            }
        }
    }
}

extension ChartSportPage {
    // Navigation Bar tùy chỉnh sạch sẽ hơn
    private var customNavBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 40, height: 40)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 2)
            }
            Spacer()
            Text("アクティビティ") // Activity
                .font(.system(size: 20, weight: .black))
            Spacer()
            Circle().fill(Color.clear).frame(width: 40) // Giữ cân bằng layout
        }
        .padding()
    }
    
    private var pickerSection: some View {
        HStack(spacing: 0) {
            ForEach(ChartRange.allCases) { range in
                Text(range.rawValue)
                    .font(.system(size: 14, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(selectedRange == range ? Color(hex: "F16A23") : Color.clear)
                    .foregroundColor(selectedRange == range ? .white : .gray)
                    .cornerRadius(10)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            selectedRange = range
                            selectedItem = nil
                        }
                    }
            }
        }
        .padding(4)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(selectedRange == .month ? "\(month)月のアクティビティ" : "統計データ")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.gray)
                .textCase(.uppercase)
            
            if let label = selectedItem, let data = currentData.first(where: { $0.label == label }) {
                let m = Calendar.current.component(.month, from: data.date)
                let mStr = String(format: "%02d", m)
                
                HStack(alignment: .bottom) {
                    Text("\(data.steps)")
                        .font(.system(size: 40, weight: .black, design: .monospaced))
                        .foregroundColor(Color(hex: "23B7F1"))
                    Text("歩")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.gray)
                        .padding(.bottom, 8)
                }
                Text(selectedRange != .year ? dateFormatter.string(from: data.date) : "\(mStr)月")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            } else {
                Text("データをタップ")
                    .font(.system(size: 28, weight: .black))
                    .foregroundColor(Color(.systemGray3))
            }
        }
    }
    private func handleTap(at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy) {
        let xPosition = location.x - geometry[proxy.plotAreaFrame].origin.x
        if let label: String = proxy.value(atX: xPosition) {
            selectedItem = ( selectedItem == label) ? nil : label
            
        }
    }
    @ViewBuilder
    private func tooltipLayer(proxy: ChartProxy, geometry: GeometryProxy) -> some View {
        if let label =  selectedItem,
           let item = currentData.first(where: { $0.label == label }),
           let xPos = proxy.position(forX: item.label),
           let yPos = proxy.position(forY: item.steps) {
            
            let xOffset = xPos + geometry[proxy.plotAreaFrame].origin.x
            let yOffset = yPos + geometry[proxy.plotAreaFrame].origin.y
            
            VStack(spacing: 0) {
                Text("\(item.steps)歩")
                    .font(.system(size: 10, weight: .bold))
                    .padding(5)
                    .background(Color.black.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(5)
                    .fixedSize()
                
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.black.opacity(0.8))
                    .offset(y: -3)
            }
            .position(x: xOffset, y: yOffset - 25)
            .transition(.opacity)
        }
    }
    
    @ViewBuilder
    private var chartSection: some View {
        if currentData.isEmpty {
            ProgressView().frame(height: 300)
        } else {
            Chart(currentData) { item in
                BarMark(
                    x: .value("時間", item.label),
                    y: .value("歩数", item.steps)
                )
                .foregroundStyle(selectedItem == item.label ?
                                 Color(hex: "23B7F1").gradient :
                                    Color(hex: "F16A23").opacity(0.8).gradient)
                .cornerRadius(6)
            }
            .frame(height: 280)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(.gray.opacity(0.1))
                    AxisValueLabel().font(.system(size: 10, weight: .bold))
                }
            }
            .chartXAxis {
                switch selectedRange{
                case .week:
                    AxisMarks { _ in
                        AxisValueLabel().font(.system(size: 10, weight: .bold))
                    }
                case .month:
                    AxisMarks(values: currentData.enumerated().compactMap { index, element in
                            // Hiển thị mốc ngày 1, 11, 21 và ngày cuối cùng
                            return (index % 5 == 0 || index == currentData.count - 1) ? element.label : nil
                        }) { value in
                            AxisGridLine().foregroundStyle(.gray.opacity(0.1))
                            
                            // Cấu hình nhãn để không bị cắt thành dấu "..."
                            AxisValueLabel(anchor: .top) { // Căn lề trên
                                if let label = value.as(String.self) {
                                    Text(label)
                                        .font(.system(size: 10, weight: .bold))
                                        .fixedSize() // QUAN TRỌNG: Buộc văn bản giữ nguyên kích thước, không cắt bớt
                                }
                            }
                        }
                case .year:
                    AxisMarks { _ in
                        AxisValueLabel().font(.system(size: 10, weight: .bold))
                    }
                }
                
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .onTapGesture { location in
                            handleTap(at: location, proxy: proxy, geometry: geometry)
                        }
                    tooltipLayer(proxy: proxy, geometry: geometry)
                }
            }
            .onAppear{
                print("Hello chart data : \(vm.monthlyData)")
            }
        }
    }
}
