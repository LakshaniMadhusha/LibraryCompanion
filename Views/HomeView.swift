import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showingNotification = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    HeaderSection()
                    
                    QuickStatsSection()
                    
                    CurrentReadingSection()
                    
                    ChallengesSection()
                    
                    RecommendationsSection()
                }
                .padding()
            }
            .background(Color.black)
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNotification = true }) {
                        Image(systemName: "bell")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNotification) {
            NotificationView()
        }
    }
}

struct HeaderSection: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Welcome back,")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text(authViewModel.currentUser?.name ?? "Reader")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            AsyncImage(url: URL(string: authViewModel.currentUser?.profileImage ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.blue)
                    )
            }
            .frame(width: 50, height: 50)
            .clipShape(Circle())
        }
        .padding(.horizontal)
    }
}

struct QuickStatsSection: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        HStack(spacing: 15) {
            StatCard(
                title: "Reading Streak",
                value: "\(authViewModel.currentUser?.readingStreak ?? 0)",
                subtitle: "days",
                icon: "flame.fill",
                color: .orange
            )
            
            StatCard(
                title: "Books Read",
                value: "\(authViewModel.currentUser?.totalBooksRead ?? 0)",
                subtitle: "total",
                icon: "book.fill",
                color: .blue
            )
            
            StatCard(
                title: "Points",
                value: "\(authViewModel.currentUser?.points ?? 0)",
                subtitle: "earned",
                icon: "star.fill",
                color: .yellow
            )
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.gray.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct CurrentReadingSection: View {
    @State private var currentBooks: [BorrowedBook] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Currently Reading")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("See All") {
                    
                }
                .foregroundColor(.blue)
                .font(.caption)
            }
            
            if currentBooks.isEmpty {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 120)
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "book")
                                .font(.title)
                                .foregroundColor(.gray)
                            
                            Text("No books currently being read")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(currentBooks) { book in
                            CurrentBookCard(book: book)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct CurrentBookCard: View {
    let book: BorrowedBook
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: book.book.coverImage ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.blue.opacity(0.3))
                    .overlay(
                        Image(systemName: "book")
                            .foregroundColor(.blue)
                    )
            }
            .frame(width: 100, height: 140)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.book.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(book.book.author)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(1)
                
                ProgressView(value: 0.6) {
                    
                } currentValueLabel: {
                    Text("60%")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            }
            .frame(width: 100)
        }
    }
}

struct ChallengesSection: View {
    @State private var challenges: [Challenge] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Active Challenges")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    
                }
                .foregroundColor(.blue)
                .font(.caption)
            }
            
            if challenges.isEmpty {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 80)
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "trophy")
                                .font(.title2)
                                .foregroundColor(.gray)
                            
                            Text("No active challenges")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    )
            } else {
                ForEach(challenges.prefix(2)) { challenge in
                    ChallengeCard(challenge: challenge)
                }
            }
        }
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: challenge.iconName)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(challenge.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("+\(challenge.pointsReward) pts")
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                Text(challenge.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                ProgressView(value: Double(challenge.currentValue), total: Double(challenge.targetValue)) {
                    
                } currentValueLabel: {
                    Text("\(challenge.currentValue)/\(challenge.targetValue)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct RecommendationsSection: View {
    @State private var recommendations: [Book] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Recommended for You")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("See All") {
                    
                }
                .foregroundColor(.blue)
                .font(.caption)
            }
            
            if recommendations.isEmpty {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 120)
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "sparkles")
                                .font(.title)
                                .foregroundColor(.gray)
                            
                            Text("Discover your next favorite book")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(recommendations.prefix(3)) { book in
                            RecommendationCard(book: book)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct RecommendationCard: View {
    let book: Book
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: book.coverImage ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.blue.opacity(0.3))
                    .overlay(
                        Image(systemName: "book")
                            .foregroundColor(.blue)
                    )
            }
            .frame(width: 120, height: 160)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(book.author)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(1)
                
                HStack {
                    ForEach(0..<min(5, Int(book.rating))) { _ in
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                    
                    Spacer()
                }
            }
            .frame(width: 120)
        }
    }
}

struct NotificationView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Notifications")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                
                Spacer()
                
                Text("No new notifications")
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
        .preferredColorScheme(.dark)
}
