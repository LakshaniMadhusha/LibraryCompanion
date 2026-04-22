import SwiftUI
import Charts

struct ChartsView: View {
    @State private var selectedChartType = ChartType.readingProgress
    @State private var selectedTimeRange = TimeRange.month
    
    enum ChartType: String, CaseIterable {
        case readingProgress = "Reading Progress"
        case borrowingTrends = "Borrowing Trends"
        case leaderboard = "Leaderboard"
        case circulation = "Circulation"
    }
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ChartTypeSelector(selectedType: $selectedChartType)
                    
                    TimeRangeSelector(selectedRange: $selectedTimeRange)
                    
                    switch selectedChartType {
                    case .readingProgress:
                        ReadingProgressChart(timeRange: selectedTimeRange)
                    case .borrowingTrends:
                        BorrowingTrendsChart(timeRange: selectedTimeRange)
                    case .leaderboard:
                        LeaderboardChart()
                    case .circulation:
                        CirculationChart(timeRange: selectedTimeRange)
                    }
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct ChartTypeSelector: View {
    @Binding var selectedType: ChartsView.ChartType
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ChartsView.ChartType.allCases, id: \.self) { type in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedType = type
                        }
                    }) {
                        Text(type.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(selectedType == type ? .black : .white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedType == type ? Color.blue : Color.white.opacity(0.1))
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
        }
    }
}

struct TimeRangeSelector: View {
    @Binding var selectedRange: ChartsView.TimeRange
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(ChartsView.TimeRange.allCases, id: \.self) { range in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedRange = range
                    }
                }) {
                    Text(range.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(selectedRange == range ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedRange == range ? Color.blue : Color.clear)
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(4)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct ReadingProgressChart: View {
    let timeRange: ChartsView.TimeRange
    @State private var progressData: [ProgressData] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Reading Progress")
                .font(.headline)
                .foregroundColor(.white)
            
            Chart(progressData) { data in
                LineMark(
                    x: .value("Date", data.date),
                    y: .value("Pages", data.pagesRead)
                )
                .foregroundStyle(Color.blue)
                .lineStyle(StrokeStyle(lineWidth: 3))
                
                AreaMark(
                    x: .value("Date", data.date),
                    y: .value("Pages", data.pagesRead)
                )
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.clear]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: timeRange == .week ? 1 : timeRange == .month ? 7 : 30)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            .foregroundStyle(.gray)
                    }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            
            ProgressStats(data: progressData)
        }
        .onAppear {
            generateProgressData()
        }
    }
    
    private func generateProgressData() {
        let calendar = Calendar.current
        let today = Date()
        let days = timeRange == .week ? 7 : timeRange == .month ? 30 : 365
        
        progressData = (0..<days).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let pagesRead = Int.random(in: 0...50)
            return ProgressData(date: date, pagesRead: pagesRead)
        }.reversed()
    }
}

struct BorrowingTrendsChart: View {
    let timeRange: ChartsView.TimeRange
    @State private var borrowingData: [BorrowingData] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Borrowing Trends")
                .font(.headline)
                .foregroundColor(.white)
            
            Chart(borrowingData) { data in
                BarMark(
                    x: .value("Date", data.date),
                    y: .value("Books", data.booksBorrowed)
                )
                .foregroundStyle(Color.green)
                .cornerRadius(4)
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: timeRange == .week ? 1 : timeRange == .month ? 7 : 30)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            .foregroundStyle(.gray)
                    }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            
            BorrowingStats(data: borrowingData)
        }
        .onAppear {
            generateBorrowingData()
        }
    }
    
    private func generateBorrowingData() {
        let calendar = Calendar.current
        let today = Date()
        let days = timeRange == .week ? 7 : timeRange == .month ? 30 : 365
        
        borrowingData = (0..<days).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let booksBorrowed = Int.random(in: 5...25)
            return BorrowingData(date: date, booksBorrowed: booksBorrowed)
        }.reversed()
    }
}

struct LeaderboardChart: View {
    @State private var leaderboardData: [LeaderboardData] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Top Readers")
                .font(.headline)
                .foregroundColor(.white)
            
            Chart(leaderboardData) { data in
                BarMark(
                    x: .value("Books", data.booksRead),
                    y: .value("Name", data.name)
                )
                .foregroundStyle(by: .value("Rank", data.rank))
                .cornerRadius(4)
            }
            .frame(height: 300)
            .chartXAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .chartForegroundStyleScale([
                1: Color.yellow,
                2: Color.gray,
                3: Color.orange,
                4: Color.blue,
                5: Color.blue
            ])
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            
            LeaderboardStats(data: leaderboardData)
        }
        .onAppear {
            generateLeaderboardData()
        }
    }
    
    private func generateLeaderboardData() {
        let names = ["Alex Chen", "Sarah Johnson", "Mike Williams", "Emma Davis", "John Smith"]
        leaderboardData = names.enumerated().map { index, name in
            LeaderboardData(
                name: name,
                booksRead: Int.random(in: 50...150) - (index * 10),
                rank: index + 1
            )
        }
    }
}

struct CirculationChart: View {
    let timeRange: ChartsView.TimeRange
    @State private var circulationData: [CirculationData] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Library Circulation")
                .font(.headline)
                .foregroundColor(.white)
            
            Chart(circulationData) { data in
                LineMark(
                    x: .value("Date", data.date),
                    y: .value("Checkouts", data.checkouts)
                )
                .foregroundStyle(Color.blue)
                .symbol(.circle)
                
                LineMark(
                    x: .value("Date", data.date),
                    y: .value("Returns", data.returns)
                )
                .foregroundStyle(Color.green)
                .symbol(.square)
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: timeRange == .week ? 1 : timeRange == .month ? 7 : 30)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            .foregroundStyle(.gray)
                    }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .chartLegend(position: .top) {
                HStack {
                    Label("Checkouts", systemImage: "circle.fill")
                        .foregroundColor(.blue)
                    Label("Returns", systemImage: "square.fill")
                        .foregroundColor(.green)
                }
                .font(.caption)
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            
            CirculationStats(data: circulationData)
        }
        .onAppear {
            generateCirculationData()
        }
    }
    
    private func generateCirculationData() {
        let calendar = Calendar.current
        let today = Date()
        let days = timeRange == .week ? 7 : timeRange == .month ? 30 : 365
        
        circulationData = (0..<days).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let checkouts = Int.random(in: 20...60)
            let returns = Int.random(in: 15...55)
            return CirculationData(date: date, checkouts: checkouts, returns: returns)
        }.reversed()
    }
}

struct ProgressStats: View {
    let data: [ProgressData]
    
    private var totalPages: Int {
        data.reduce(0) { $0 + $1.pagesRead }
    }
    
    private var averagePages: Double {
        guard !data.isEmpty else { return 0 }
        return Double(totalPages) / Double(data.count)
    }
    
    private var maxPages: Int {
        data.map(\.pagesRead).max() ?? 0
    }
    
    var body: some View {
        HStack(spacing: 20) {
            StatBox(title: "Total Pages", value: "\(totalPages)", color: .blue)
            StatBox(title: "Daily Average", value: "\(Int(averagePages))", color: .green)
            StatBox(title: "Best Day", value: "\(maxPages)", color: .orange)
        }
    }
}

struct BorrowingStats: View {
    let data: [BorrowingData]
    
    private var totalBooks: Int {
        data.reduce(0) { $0 + $1.booksBorrowed }
    }
    
    private var averageBooks: Double {
        guard !data.isEmpty else { return 0 }
        return Double(totalBooks) / Double(data.count)
    }
    
    private var maxBooks: Int {
        data.map(\.booksBorrowed).max() ?? 0
    }
    
    var body: some View {
        HStack(spacing: 20) {
            StatBox(title: "Total Books", value: "\(totalBooks)", color: .green)
            StatBox(title: "Daily Average", value: "\(Int(averageBooks))", color: .blue)
            StatBox(title: "Peak Day", value: "\(maxBooks)", color: .orange)
        }
    }
}

struct LeaderboardStats: View {
    let data: [LeaderboardData]
    
    private var totalBooks: Int {
        data.reduce(0) { $0 + $1.booksRead }
    }
    
    private var averageBooks: Double {
        guard !data.isEmpty else { return 0 }
        return Double(totalBooks) / Double(data.count)
    }
    
    var body: some View {
        HStack(spacing: 20) {
            StatBox(title: "Total Books", value: "\(totalBooks)", color: .yellow)
            StatBox(title: "Average", value: "\(Int(averageBooks))", color: .blue)
            StatBox(title: "Top Reader", value: data.first?.name ?? "N/A", color: .green)
        }
    }
}

struct CirculationStats: View {
    let data: [CirculationData]
    
    private var totalCheckouts: Int {
        data.reduce(0) { $0 + $1.checkouts }
    }
    
    private var totalReturns: Int {
        data.reduce(0) { $0 + $1.returns }
    }
    
    var body: some View {
        HStack(spacing: 20) {
            StatBox(title: "Checkouts", value: "\(totalCheckouts)", color: .blue)
            StatBox(title: "Returns", value: "\(totalReturns)", color: .green)
            StatBox(title: "Active", value: "\(totalCheckouts - totalReturns)", color: .orange)
        }
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
}

struct ProgressData: Identifiable {
    let id = UUID()
    let date: Date
    let pagesRead: Int
}

struct BorrowingData: Identifiable {
    let id = UUID()
    let date: Date
    let booksBorrowed: Int
}

struct LeaderboardData: Identifiable {
    let id = UUID()
    let name: String
    let booksRead: Int
    let rank: Int
}

struct CirculationData: Identifiable {
    let id = UUID()
    let date: Date
    let checkouts: Int
    let returns: Int
}

#Preview {
    ChartsView()
        .preferredColorScheme(.dark)
}
