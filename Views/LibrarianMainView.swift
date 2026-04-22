import SwiftUI

struct LibrarianMainView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            LibrarianDashboardView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Dashboard")
                }
                .tag(0)
            
            LibrarianBooksView()
                .tabItem {
                    Image(systemName: "books.vertical.fill")
                    Text("Books")
                }
                .tag(1)
            
            LibrarianUsersView()
                .tabItem {
                    Image(systemName: "person.3.fill")
                    Text("Users")
                }
                .tag(2)
            
            LibrarianReportsView()
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("Reports")
                }
                .tag(3)
        }
        .accentColor(.blue)
        .onAppear {
            appState.selectedTab = selectedTab
        }
    }
}

struct LibrarianDashboardView: View {
    @State private var stats: LibrarianStats?
    @State private var recentActivities: [LibrarianActivity] = []
    @State private var overdueBooks: [BorrowedBook] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    HeaderSection(title: "Librarian Dashboard")
                    
                    StatsGridSection(stats: stats)
                    
                    QuickActionsSection()
                    
                    OverdueBooksSection(books: overdueBooks)
                    
                    RecentActivitiesSection(activities: recentActivities)
                }
                .padding()
            }
            .background(Color.black)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        appState.isLibrarian = false
                    }) {
                        Text("Switch to User")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .onAppear {
            loadDashboardData()
        }
    }
}

struct HeaderSection: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: {
                
            }) {
                Image(systemName: "bell")
                    .foregroundColor(.white)
            }
        }
    }
}

struct StatsGridSection: View {
    let stats: LibrarianStats?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Overview")
                .font(.headline)
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 15) {
                LibrarianStatCard(
                    title: "Total Books",
                    value: stats?.totalBooks ?? 0,
                    icon: "books.vertical.fill",
                    color: .blue
                )
                
                LibrarianStatCard(
                    title: "Active Loans",
                    value: stats?.activeLoans ?? 0,
                    icon: "book.fill",
                    color: .green
                )
                
                LibrarianStatCard(
                    title: "Overdue",
                    value: stats?.overdueBooks ?? 0,
                    icon: "exclamationmark.triangle.fill",
                    color: .red
                )
                
                LibrarianStatCard(
                    title: "Total Users",
                    value: stats?.totalUsers ?? 0,
                    icon: "person.3.fill",
                    color: .orange
                )
            }
        }
    }
}

struct LibrarianStatCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text("\(value)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

struct QuickActionsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                QuickActionButton(
                    icon: "plus.circle.fill",
                    title: "Add Book",
                    color: .blue
                ) {
                    
                }
                
                QuickActionButton(
                    icon: "qrcode.viewfinder",
                    title: "Scan Book",
                    color: .green
                ) {
                    
                }
                
                QuickActionButton(
                    icon: "person.badge.plus",
                    title: "Add User",
                    color: .orange
                ) {
                    
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct OverdueBooksSection: View {
    let books: [BorrowedBook]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Overdue Books")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    
                }
                .foregroundColor(.blue)
                .font(.caption)
            }
            
            if books.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.circle")
                        .font(.title2)
                        .foregroundColor(.green)
                    
                    Text("No overdue books")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)
            } else {
                ForEach(books.prefix(3)) { book in
                    OverdueBookRow(book: book)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct OverdueBookRow: View {
    let book: BorrowedBook
    
    private var daysOverdue: Int {
        Calendar.current.dateComponents([.day], from: book.dueDate, to: Date()).day ?? 0
    }
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: book.book.coverImage ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.blue.opacity(0.3))
                    .overlay(
                        Image(systemName: "book")
                            .foregroundColor(.blue)
                    )
            }
            .frame(width: 40, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.book.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("Due: \(book.dueDate, style: .date)")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("\(daysOverdue) days overdue")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            Button(action: {
                
            }) {
                Text("Notify")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.red)
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 8)
    }
}

struct RecentActivitiesSection: View {
    let activities: [LibrarianActivity]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Activities")
                .font(.headline)
                .foregroundColor(.white)
            
            if activities.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "clock")
                        .font(.title2)
                        .foregroundColor(.gray)
                    
                    Text("No recent activities")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)
            } else {
                ForEach(activities.prefix(5)) { activity in
                    LibrarianActivityRow(activity: activity)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct LibrarianActivityRow: View {
    let activity: LibrarianActivity
    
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
        .padding(.vertical, 6)
    }
}

struct LibrarianBooksView: View {
    @State private var books: [Book] = []
    @State private var searchText = ""
    @State private var showingAddBook = false
    @State private var selectedBook: Book?
    @State private var showingBookDetail = false
    
    var filteredBooks: [Book] {
        if searchText.isEmpty {
            return books
        } else {
            return books.filter { book in
                book.title.localizedCaseInsensitiveContains(searchText) ||
                book.author.localizedCaseInsensitiveContains(searchText) ||
                book.isbn.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchBar(text: $searchText, placeholder: "Search books...")
                
                if filteredBooks.isEmpty {
                    EmptyStateView(
                        icon: "books.vertical",
                        title: "No books found",
                        subtitle: "Try adjusting your search or add new books"
                    )
                } else {
                    BooksListView(books: filteredBooks) { book in
                        selectedBook = book
                        showingBookDetail = true
                    }
                }
            }
            .navigationTitle("Books Management")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBook = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddBook) {
            AddBookView()
        }
        .sheet(isPresented: $showingBookDetail) {
            if let book = selectedBook {
                LibrarianBookDetailView(book: book)
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.white)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 10) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
}

struct BooksListView: View {
    let books: [Book]
    let onBookTap: (Book) -> Void
    
    var body: some View {
        List {
            ForEach(books) { book in
                Button(action: { onBookTap(book) }) {
                    LibrarianBookRow(book: book)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .listStyle(PlainListStyle())
        .background(Color.black)
        .scrollContentBackground(.hidden)
    }
}

struct LibrarianBookRow: View {
    let book: Book
    
    var body: some View {
        HStack(spacing: 15) {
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
            .frame(width: 50, height: 70)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(book.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(book.author)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                HStack {
                    Text(book.genre)
                        .font(.caption2)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                    
                    Spacer()
                    
                    Text("\(book.availableCopies)/\(book.totalCopies)")
                        .font(.caption)
                        .foregroundColor(book.availableCopies > 0 ? .green : .red)
                        .fontWeight(.medium)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

struct LibrarianUsersView: View {
    @State private var users: [User] = []
    @State private var searchText = ""
    @State private var showingAddUser = false
    
    var filteredUsers: [User] {
        if searchText.isEmpty {
            return users
        } else {
            return users.filter { user in
                user.name.localizedCaseInsensitiveContains(searchText) ||
                user.email.localizedCaseInsensitiveContains(searchText) ||
                (user.studentId?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchBar(text: $searchText, placeholder: "Search users...")
                
                if filteredUsers.isEmpty {
                    EmptyStateView(
                        icon: "person.3",
                        title: "No users found",
                        subtitle: "Try adjusting your search or add new users"
                    )
                } else {
                    UsersListView(users: filteredUsers)
                }
            }
            .navigationTitle("Users Management")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddUser = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddUser) {
            AddUserView()
        }
    }
}

struct UsersListView: View {
    let users: [User]
    
    var body: some View {
        List {
            ForEach(users) { user in
                UserRow(user: user)
            }
        }
        .listStyle(PlainListStyle())
        .background(Color.black)
        .scrollContentBackground(.hidden)
    }
}

struct UserRow: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 15) {
            AsyncImage(url: URL(string: user.profileImage ?? "")) { image in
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
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text(user.email)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                HStack {
                    if let studentId = user.studentId {
                        Text("ID: \(studentId)")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    Text("\(user.borrowedBooks.count) books")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct LibrarianReportsView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Reports and Analytics")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Detailed analytics and reports will be available here")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct AddBookView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var author = ""
    @State private var isbn = ""
    @State private var genre = ""
    @State private var description = ""
    @State private var publishedYear = ""
    @State private var pageCount = ""
    @State private var totalCopies = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Book Information") {
                    TextField("Title", text: $title)
                    TextField("Author", text: $author)
                    TextField("ISBN", text: $isbn)
                    TextField("Genre", text: $genre)
                }
                
                Section("Details") {
                    TextField("Published Year", text: $publishedYear)
                    TextField("Page Count", text: $pageCount)
                    TextField("Total Copies", text: $totalCopies)
                }
                
                Section("Description") {
                    TextEditor(text: $description)
                        .frame(height: 100)
                }
            }
            .background(Color.black)
            .scrollContentBackground(.hidden)
            .foregroundColor(.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                    .disabled(title.isEmpty || author.isEmpty)
                }
            }
        }
    }
}

struct AddUserView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var studentId = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("User Information") {
                    TextField("Full Name", text: $name)
                    TextField("Email", text: $email)
                    TextField("Student ID (Optional)", text: $studentId)
                }
            }
            .background(Color.black)
            .scrollContentBackground(.hidden)
            .foregroundColor(.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                    .disabled(name.isEmpty || email.isEmpty)
                }
            }
        }
    }
}

struct LibrarianBookDetailView: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    AsyncImage(url: URL(string: book.coverImage ?? "")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.3))
                            .frame(height: 200)
                            .overlay(
                                Image(systemName: "book")
                                    .font(.largeTitle)
                                    .foregroundColor(.blue)
                            )
                    }
                    .frame(height: 200)
                    .cornerRadius(12)
                    
                    VStack(spacing: 15) {
                        Text(book.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("by \(book.author)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    VStack(spacing: 10) {
                        InfoRow(title: "ISBN", value: book.isbn)
                        InfoRow(title: "Genre", value: book.genre)
                        InfoRow(title: "Published", value: "\(book.publishedYear)")
                        InfoRow(title: "Pages", value: "\(book.pageCount)")
                        InfoRow(title: "Available", value: "\(book.availableCopies)/\(book.totalCopies)")
                        InfoRow(title: "Location", value: book.location)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    
                    HStack(spacing: 15) {
                        Button("Edit") {
                            
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue)
                        .cornerRadius(25)
                        
                        Button("Delete") {
                            
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.red)
                        .cornerRadius(25)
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

struct LibrarianStats {
    let totalBooks: Int
    let activeLoans: Int
    let overdueBooks: Int
    let totalUsers: Int
    
    init(totalBooks: Int = 0, activeLoans: Int = 0, overdueBooks: Int = 0, totalUsers: Int = 0) {
        self.totalBooks = totalBooks
        self.activeLoans = activeLoans
        self.overdueBooks = overdueBooks
        self.totalUsers = totalUsers
    }
}

struct LibrarianActivity: Identifiable {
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

extension LibrarianDashboardView {
    private func loadDashboardData() {
        stats = LibrarianStats(
            totalBooks: 1250,
            activeLoans: 342,
            overdueBooks: 23,
            totalUsers: 856
        )
        
        recentActivities = [
            LibrarianActivity(title: "New Book Added", description: "The Great Gatsby by F. Scott Fitzgerald", iconName: "plus.circle.fill", color: .green),
            LibrarianActivity(title: "Book Returned", description: "To Kill a Mockingbird returned by John Doe", iconName: "checkmark.circle.fill", color: .blue),
            LibrarianActivity(title: "New User Registered", description: "Jane Smith joined the library", iconName: "person.badge.plus.fill", color: .orange)
        ]
    }
}

#Preview {
    LibrarianMainView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
