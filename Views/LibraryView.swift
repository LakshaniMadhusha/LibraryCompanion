import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedFilter = FilterType.all
    @State private var borrowedBooks: [BorrowedBook] = []
    @State private var showingScanner = false
    @State private var showingBookDetail = false
    @State private var selectedBook: BorrowedBook?
    
    enum FilterType: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case overdue = "Overdue"
        case returned = "Returned"
    }
    
    var filteredBooks: [BorrowedBook] {
        switch selectedFilter {
        case .all:
            return borrowedBooks
        case .active:
            return borrowedBooks.filter { $0.status == .active }
        case .overdue:
            return borrowedBooks.filter { $0.status == .overdue }
        case .returned:
            return borrowedBooks.filter { $0.status == .returned }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                FilterSection(selectedFilter: $selectedFilter)
                
                if filteredBooks.isEmpty {
                    EmptyStateView()
                } else {
                    BooksList(books: filteredBooks) { book in
                        selectedBook = book
                        showingBookDetail = true
                    }
                }
            }
            .navigationTitle("My Library")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingScanner = true }) {
                        Image(systemName: "qrcode.viewfinder")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showingScanner) {
            BookScannerView()
        }
        .sheet(isPresented: $showingBookDetail) {
            if let book = selectedBook {
                BookDetailView(book: book)
            }
        }
    }
}

struct FilterSection: View {
    @Binding var selectedFilter: LibraryView.FilterType
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(LibraryView.FilterType.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        isSelected: selectedFilter == filter,
                        action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = filter
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 10)
        .background(Color.black)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.blue : Color.white.opacity(0.1))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "books.vertical")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 10) {
                Text("No books in your library")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("Start by scanning a book or browsing the discovery section")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                
            }) {
                HStack {
                    Image(systemName: "qrcode.viewfinder")
                    Text("Scan a Book")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(25)
            }
            .padding(.top, 20)
            
            Spacer()
        }
    }
}

struct BooksList: View {
    let books: [BorrowedBook]
    let onBookTap: (BorrowedBook) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach(books) { book in
                    BookRow(book: book, onTap: { onBookTap(book) })
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
}

struct BookRow: View {
    let book: BorrowedBook
    let onTap: () -> Void
    
    private var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: book.dueDate).day ?? 0
    }
    
    private var statusColor: Color {
        switch book.status {
        case .active:
            return daysUntilDue <= 3 ? .orange : .green
        case .overdue:
            return .red
        case .returned:
            return .gray
        case .renewed:
            return .blue
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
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
                .frame(width: 60, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(book.book.title)
                            .font(.headline)
                            .foregroundColor(.white)
                            .lineLimit(2)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Circle()
                                .fill(statusColor)
                                .frame(width: 8, height: 8)
                            
                            Text(book.status.rawValue)
                                .font(.caption2)
                                .foregroundColor(statusColor)
                        }
                    }
                    
                    Text(book.book.author)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    HStack {
                        Image(systemName: "calendar")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text("Due: \(book.dueDate, style: .date)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        if book.status == .active {
                            Text("\(daysUntilDue) days left")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(daysUntilDue <= 3 ? .orange : .green)
                        } else if book.status == .overdue {
                            Text("\(abs(daysUntilDue)) days overdue")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.red)
                        }
                    }
                    
                    if book.fine > 0 {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.caption)
                                .foregroundColor(.red)
                            
                            Text("Fine: $\(String(format: "%.2f", book.fine))")
                                .font(.caption)
                                .foregroundColor(.red)
                            
                            Spacer()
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
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BookDetailView: View {
    let book: BorrowedBook
    @Environment(\.dismiss) private var dismiss
    @State private var showingRenewAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    BookCoverSection(book: book.book)
                    
                    BookInfoSection(book: book)
                    
                    ActionButtonsSection(book: book, showingRenewAlert: $showingRenewAlert)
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
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .alert("Renew Book", isPresented: $showingRenewAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Renew") {
                
            }
        } message: {
            Text("Would you like to renew \"\(book.book.title)\" for another 14 days?")
        }
    }
}

struct BookCoverSection: View {
    let book: Book
    
    var body: some View {
        VStack(spacing: 15) {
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
            .shadow(radius: 10)
            
            VStack(spacing: 5) {
                Text(book.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(book.author)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
}

struct BookInfoSection: View {
    let book: BorrowedBook
    
    private var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: book.dueDate).day ?? 0
    }
    
    var body: some View {
        VStack(spacing: 15) {
            InfoRow(title: "ISBN", value: book.book.isbn)
            InfoRow(title: "Genre", value: book.book.genre)
            InfoRow(title: "Pages", value: "\(book.book.pageCount)")
            InfoRow(title: "Language", value: book.book.language)
            InfoRow(title: "Location", value: book.book.location)
            InfoRow(title: "Borrow Date", value: book.borrowDate, style: .date)
            InfoRow(title: "Due Date", value: book.dueDate, style: .date)
            
            if book.fine > 0 {
                InfoRow(title: "Fine", value: "$\(String(format: "%.2f", book.fine))", valueColor: .red)
            }
            
            HStack {
                Text("Status")
                    .foregroundColor(.gray)
                    .frame(width: 100, alignment: .leading)
                
                Spacer()
                
                Text(book.status.rawValue)
                    .fontWeight(.medium)
                    .foregroundColor(statusColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
    
    private var statusColor: Color {
        switch book.status {
        case .active:
            return daysUntilDue <= 3 ? .orange : .green
        case .overdue:
            return .red
        case .returned:
            return .gray
        case .renewed:
            return .blue
        }
    }
}

struct InfoRow: View {
    let title: String
    let value: Any
    let style: Text.DateStyle?
    let valueColor: Color
    
    init(title: String, value: Any, style: Text.DateStyle? = nil, valueColor: Color = .white) {
        self.title = title
        self.value = value
        self.style = style
        self.valueColor = valueColor
    }
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
                .frame(width: 100, alignment: .leading)
            
            Spacer()
            
            if let date = value as? Date, let style = style {
                Text(date, style: style)
                    .foregroundColor(valueColor)
            } else {
                Text("\(value)")
                    .foregroundColor(valueColor)
            }
        }
    }
}

struct ActionButtonsSection: View {
    let book: BorrowedBook
    @Binding var showingRenewAlert: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            if book.status == .active {
                Button(action: {
                    showingRenewAlert = true
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Renew Book")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(25)
                }
                
                Button(action: {
                    
                }) {
                    HStack {
                        Image(systemName: "book.closed")
                        Text("Mark as Returned")
                    }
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
            
            if book.fine > 0 {
                Button(action: {
                    
                }) {
                    HStack {
                        Image(systemName: "creditcard")
                        Text("Pay Fine ($\(String(format: "%.2f", book.fine)))")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.green)
                    .cornerRadius(25)
                }
            }
        }
    }
}

#Preview {
    LibraryView()
        .environmentObject(AuthViewModel())
        .preferredColorScheme(.dark)
}
