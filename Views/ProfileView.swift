import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    @State private var showingAbout = false
    @State private var showingSignOutAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ProfileHeaderSection(user: authViewModel.currentUser)
                    
                    QuickActionsSection(showingEditProfile: $showingEditProfile, showingSettings: $showingSettings)
                    
                    ReadingStatsSection(user: authViewModel.currentUser)
                    
                    RecentActivitySection()
                    
                    MenuOptionsSection(
                        showingAbout: $showingAbout,
                        showingSignOutAlert: $showingSignOutAlert,
                        onSignOut: {
                            authViewModel.signOut()
                        }
                    )
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileView()
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                authViewModel.signOut()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
}

struct ProfileHeaderSection: View {
    let user: User?
    
    var body: some View {
        VStack(spacing: 15) {
            AsyncImage(url: URL(string: user?.profileImage ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                    )
            }
            .frame(width: 100, height: 100)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.blue.opacity(0.5), lineWidth: 3)
            )
            
            VStack(spacing: 5) {
                Text(user?.name ?? "User")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(user?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                if let studentId = user?.studentId {
                    Text("Student ID: \(studentId)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            HStack(spacing: 30) {
                VStack(spacing: 5) {
                    Text("\(user?.totalBooksRead ?? 0)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Books")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 5) {
                    Text("\(user?.readingStreak ?? 0)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Streak")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 5) {
                    Text("\(user?.points ?? 0)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Points")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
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

struct QuickActionsSection: View {
    @Binding var showingEditProfile: Bool
    @Binding var showingSettings: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            Button(action: { showingEditProfile = true }) {
                HStack {
                    Image(systemName: "person.crop.circle")
                        .font(.title3)
                    Text("Edit Profile")
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(10)
            }
            
            Button(action: { showingSettings = true }) {
                HStack {
                    Image(systemName: "gearshape")
                        .font(.title3)
                    Text("Settings")
                }
                .font(.subheadline)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue, lineWidth: 2)
                )
            }
        }
    }
}

struct ReadingStatsSection: View {
    let user: User?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Reading Statistics")
                .font(.headline)
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                StatRow(title: "Current Level", value: user?.level ?? "Beginner", color: .blue)
                StatRow(title: "Total Points", value: "\(user?.points ?? 0)", color: .green)
                StatRow(title: "Badges Earned", value: "\(user?.badges.count ?? 0)", color: .yellow)
                StatRow(title: "Active Challenges", value: "\(user?.currentChallenges.count ?? 0)", color: .orange)
                StatRow(title: "Completed Challenges", value: "\(user?.completedChallenges.count ?? 0)", color: .purple)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct StatRow: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(value)
                .foregroundColor(color)
                .fontWeight(.semibold)
        }
    }
}

struct RecentActivitySection: View {
    @State private var activities: [Activity] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Activity")
                .font(.headline)
                .foregroundColor(.white)
            
            if activities.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "clock")
                        .font(.title2)
                        .foregroundColor(.gray)
                    
                    Text("No recent activity")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)
            } else {
                ForEach(activities.prefix(3)) { activity in
                    ActivityRow(activity: activity)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ActivityRow: View {
    let activity: Activity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.iconName)
                .font(.title3)
                .foregroundColor(activity.color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Text(activity.description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(activity.timestamp, style: .relative)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
}

struct MenuOptionsSection: View {
    @Binding var showingAbout: Bool
    @Binding var showingSignOutAlert: Bool
    let onSignOut: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            MenuOptionRow(
                icon: "info.circle",
                title: "About",
                action: { showingAbout = true }
            )
            
            MenuOptionRow(
                icon: "questionmark.circle",
                title: "Help & Support",
                action: {
                    
                }
            )
            
            MenuOptionRow(
                icon: "doc.text",
                title: "Terms & Privacy",
                action: {
                    
                }
            )
            
            MenuOptionRow(
                icon: "star",
                title: "Rate App",
                action: {
                    
                }
            )
            
            MenuOptionRow(
                icon: "arrow.right.square",
                title: "Sign Out",
                isDestructive: true,
                action: { showingSignOutAlert = true }
            )
        }
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct MenuOptionRow: View {
    let icon: String
    let title: String
    let isDestructive: Bool
    let action: () -> Void
    
    init(icon: String, title: String, isDestructive: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.isDestructive = isDestructive
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(isDestructive ? .red : .blue)
                    .frame(width: 25)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(isDestructive ? .red : .white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .buttonStyle(PlainButtonStyle())
        
        if title != "Sign Out" {
            Divider()
                .background(Color.white.opacity(0.1))
        }
    }
}

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var studentId: String = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 15) {
                        Button(action: {
                            
                        }) {
                            AsyncImage(url: URL(string: authViewModel.currentUser?.profileImage ?? "")) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Circle()
                                    .fill(Color.blue.opacity(0.3))
                                    .overlay(
                                        Image(systemName: "camera")
                                            .foregroundColor(.blue)
                                    )
                            }
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                        }
                        
                        Text("Change Photo")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    
                    VStack(spacing: 15) {
                        TextField("Name", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                        
                        TextField("Email", text: $email)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        
                        TextField("Student ID", text: $studentId)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    Button(action: {
                        isLoading = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            isLoading = false
                            dismiss()
                        }
                    }) {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(25)
                    }
                    .disabled(isLoading)
                    .opacity(isLoading ? 0.6 : 1)
                }
                .padding()
            }
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .onAppear {
            name = authViewModel.currentUser?.name ?? ""
            email = authViewModel.currentUser?.email ?? ""
            studentId = authViewModel.currentUser?.studentId ?? ""
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            }
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var notificationsEnabled = true
    @State private var faceIDEnabled = true
    @State private var darkModeEnabled = true
    
    var body: some View {
        NavigationView {
            List {
                Section("Notifications") {
                    Toggle("Push Notifications", isOn: $notificationsEnabled)
                    Toggle("Due Date Reminders", isOn: $notificationsEnabled)
                    Toggle("New Book Alerts", isOn: $notificationsEnabled)
                }
                
                Section("Security") {
                    Toggle("Face ID Login", isOn: $faceIDEnabled)
                }
                
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: $darkModeEnabled)
                }
                
                Section("Reading Preferences") {
                    HStack {
                        Text("Default Loan Period")
                        Spacer()
                        Text("14 days")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Auto-Renew")
                        Spacer()
                        Text("Disabled")
                            .foregroundColor(.gray)
                    }
                }
            }
            .background(Color.black)
            .scrollContentBackground(.hidden)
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

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Smart Library Companion")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    VStack(spacing: 15) {
                        Text("Your intelligent reading companion for discovering, borrowing, and managing books from your library.")
                            .font(.body)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Features:")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                FeatureRow(icon: "faceid", text: "Face ID authentication")
                                FeatureRow(icon: "qrcode.viewfinder", text: "Barcode scanning")
                                FeatureRow(icon: "chart.bar", text: "Reading progress tracking")
                                FeatureRow(icon: "trophy", text: "Challenges and rewards")
                                FeatureRow(icon: "bell", text: "Due date reminders")
                            }
                        }
                    }
                    
                    VStack(spacing: 10) {
                        Text("© 2024 Smart Library Companion")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text("Made with ❤️ for book lovers")
                            .font(.caption)
                            .foregroundColor(.gray)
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

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }
}

struct Activity: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let color: Color
    let timestamp: Date
    
    init(title: String, description: String, iconName: String, color: Color) {
        self.title = title
        self.description = description
        self.iconName = iconName
        self.color = color
        self.timestamp = Date()
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
