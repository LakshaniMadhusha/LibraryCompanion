import SwiftUI

struct RewardsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedTab = 0
    @State private var challenges: [Challenge] = []
    @State private var badges: [Badge] = []
    @State private var leaderboard: [LeaderboardEntry] = []
    @State private var showingChallengeDetail = false
    @State private var selectedChallenge: Challenge?
    
    let tabs = ["Active", "Completed", "All"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    UserStatsSection()
                    
                    TabSegmentedControl(selectedTab: $selectedTab, tabs: tabs)
                    
                    ChallengesSection(
                        challenges: filteredChallenges,
                        onChallengeTap: { challenge in
                            selectedChallenge = challenge
                            showingChallengeDetail = true
                        }
                    )
                    
                    BadgesSection(badges: badges)
                    
                    LeaderboardSection(leaderboard: leaderboard)
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Rewards")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingChallengeDetail) {
            if let challenge = selectedChallenge {
                ChallengeDetailView(challenge: challenge)
            }
        }
    }
    
    private var filteredChallenges: [Challenge] {
        switch selectedTab {
        case 0:
            return challenges.filter { !$0.isCompleted }
        case 1:
            return challenges.filter { $0.isCompleted }
        default:
            return challenges
        }
    }
}

struct UserStatsSection: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(authViewModel.currentUser?.points ?? 0)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Total Points")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 5) {
                    Text(authViewModel.currentUser?.level ?? "Beginner")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Text("Current Level")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            ProgressView(value: Double(authViewModel.currentUser?.points ?? 0), total: 1000) {
                
            } currentValueLabel: {
                Text("\(authViewModel.currentUser?.points ?? 0)/1000")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            
            HStack(spacing: 20) {
                StatItem(
                    icon: "flame.fill",
                    value: "\(authViewModel.currentUser?.readingStreak ?? 0)",
                    label: "Day Streak",
                    color: .orange
                )
                
                StatItem(
                    icon: "book.fill",
                    value: "\(authViewModel.currentUser?.totalBooksRead ?? 0)",
                    label: "Books Read",
                    color: .blue
                )
                
                StatItem(
                    icon: "trophy.fill",
                    value: "\(authViewModel.currentUser?.badges.count ?? 0)",
                    label: "Badges",
                    color: .yellow
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TabSegmentedControl: View {
    @Binding var selectedTab: Int
    let tabs: [String]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = index
                    }
                }) {
                    Text(tabs[index])
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(selectedTab == index ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedTab == index ? Color.blue : Color.clear)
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

struct ChallengesSection: View {
    let challenges: [Challenge]
    let onChallengeTap: (Challenge) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Challenges")
                .font(.headline)
                .foregroundColor(.white)
            
            if challenges.isEmpty {
                EmptyChallengesView()
            } else {
                ForEach(challenges) { challenge in
                    ChallengeRow(challenge: challenge, onTap: { onChallengeTap(challenge) })
                }
            }
        }
    }
}

struct EmptyChallengesView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "target")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("No challenges yet")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Text("Complete challenges to earn points and badges!")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }
}

struct ChallengeRow: View {
    let challenge: Challenge
    let onTap: () -> Void
    
    private var progress: Double {
        Double(challenge.currentValue) / Double(challenge.targetValue)
    }
    
    private var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: challenge.deadline).day ?? 0
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                Image(systemName: challenge.iconName)
                    .font(.title2)
                    .foregroundColor(challenge.isCompleted ? .green : .blue)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(challenge.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("+\(challenge.pointsReward)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            
                            Text("pts")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Text(challenge.description)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    
                    ProgressView(value: progress) {
                        
                    } currentValueLabel: {
                        Text("\(challenge.currentValue)/\(challenge.targetValue)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .progressViewStyle(LinearProgressViewStyle(tint: challenge.isCompleted ? .green : .blue))
                    
                    HStack {
                        Text(challenge.type.rawValue)
                            .font(.caption2)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(4)
                        
                        Spacer()
                        
                        if !challenge.isCompleted {
                            Text("\(daysRemaining) days left")
                                .font(.caption2)
                                .foregroundColor(daysRemaining <= 3 ? .orange : .gray)
                        } else {
                            Text("Completed")
                                .font(.caption2)
                                .foregroundColor(.green)
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(challenge.isCompleted ? Color.green.opacity(0.3) : Color.blue.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BadgesSection: View {
    let badges: [Badge]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Badges")
                .font(.headline)
                .foregroundColor(.white)
            
            if badges.isEmpty {
                EmptyBadgesView()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(badges.prefix(5)) { badge in
                            BadgeCard(badge: badge)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct EmptyBadgesView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "rosette")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("No badges earned yet")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Text("Complete challenges to earn badges!")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }
}

struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: badge.iconName)
                .font(.title)
                .foregroundColor(.yellow)
                .frame(width: 60, height: 60)
                .background(Color.yellow.opacity(0.2))
                .clipShape(Circle())
            
            VStack(spacing: 5) {
                Text(badge.name)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(badge.description)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(width: 80)
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct LeaderboardSection: View {
    let leaderboard: [LeaderboardEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Leaderboard")
                .font(.headline)
                .foregroundColor(.white)
            
            if leaderboard.isEmpty {
                EmptyLeaderboardView()
            } else {
                ForEach(leaderboard.prefix(5)) { entry in
                    LeaderboardRow(entry: entry)
                }
            }
        }
    }
}

struct EmptyLeaderboardView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "list.number")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("Leaderboard will be available soon")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 20)
    }
}

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 15) {
            Text("\(entry.rank)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(entry.rank <= 3 ? .yellow : .gray)
                .frame(width: 30)
            
            AsyncImage(url: URL(string: entry.profileImage ?? "")) { image in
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
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text(entry.level)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.points)")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("points")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ChallengeDetailView: View {
    let challenge: Challenge
    @Environment(\.dismiss) private var dismiss
    
    private var progress: Double {
        Double(challenge.currentValue) / Double(challenge.targetValue)
    }
    
    private var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: challenge.deadline).day ?? 0
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 15) {
                        Image(systemName: challenge.iconName)
                            .font(.system(size: 60))
                            .foregroundColor(challenge.isCompleted ? .green : .blue)
                        
                        Text(challenge.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(challenge.description)
                            .font(.body)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    VStack(spacing: 15) {
                        HStack {
                            Text("Progress")
                                .foregroundColor(.gray)
                            
                            Spacer()
                            
                            Text("\(challenge.currentValue) / \(challenge.targetValue)")
                                .foregroundColor(.white)
                        }
                        
                        ProgressView(value: progress)
                            .progressViewStyle(LinearProgressViewStyle(tint: challenge.isCompleted ? .green : .blue))
                        
                        HStack {
                            Text("Completion")
                                .foregroundColor(.gray)
                            
                            Spacer()
                            
                            Text("\(Int(progress * 100))%")
                                .foregroundColor(challenge.isCompleted ? .green : .blue)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    
                    VStack(spacing: 10) {
                        InfoRow(title: "Type", value: challenge.type.rawValue)
                        InfoRow(title: "Reward", value: "+\(challenge.pointsReward) points")
                        InfoRow(title: "Deadline", value: challenge.deadline, style: .date)
                        InfoRow(title: "Days Left", value: "\(daysRemaining) days")
                        InfoRow(title: "Status", value: challenge.isCompleted ? "Completed" : "In Progress")
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    
                    if !challenge.isCompleted {
                        Button(action: {
                            
                        }) {
                            Text("Get Tips to Complete")
                                .font(.headline)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.blue, lineWidth: 2)
                                )
                        }
                    }
                }
                .padding()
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

struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let rank: Int
    let name: String
    let profileImage: String?
    let level: String
    let points: Int
}

#Preview {
    RewardsView()
        .environmentObject(AuthViewModel())
        .preferredColorScheme(.dark)
}
