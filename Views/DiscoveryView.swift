import SwiftUI

struct DiscoveryView: View {
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var books: [Book] = []
    @State private var showingScanner = false
    @State private var selectedBook: Book?
    @State private var showingBookDetail = false
    
    let categories = ["All", "Fiction", "Non-Fiction", "Science", "History", "Biography", "Technology", "Art", "Mystery", "Romance"]
    
    var filteredBooks: [Book] {
        var filtered = books
        
        if !searchText.isEmpty {
            filtered = filtered.filter { book in
                book.title.localizedCaseInsensitiveContains(searchText) ||
                book.author.localizedCaseInsensitiveContains(searchText) ||
                book.genre.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if selectedCategory != "All" {
            filtered = filtered.filter { $0.genre == selectedCategory }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchSection(searchText: $searchText)
                
                CategorySection(selectedCategory: $selectedCategory, categories: categories)
                
                if filteredBooks.isEmpty {
                    EmptyDiscoveryState()
                } else {
                    BooksGrid(books: filteredBooks) { book in
                        selectedBook = book
                        showingBookDetail = true
                    }
                }
            }
            .navigationTitle("Discover")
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
                DiscoveryBookDetailView(book: book)
            }
        }
    }
}

struct SearchSection: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search books, authors, genres...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .foregroundColor(.white)
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
}

struct CategorySection: View {
    @Binding var selectedCategory: String
    let categories: [String]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    CategoryChip(
                        title: category,
                        isSelected: selectedCategory == category,
                        action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedCategory = category
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 5)
    }
}

struct CategoryChip: View {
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

struct EmptyDiscoveryState: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 10) {
                Text("No books found")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("Try adjusting your search or browse different categories")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
}

struct BooksGrid: View {
    let books: [Book]
    let onBookTap: (Book) -> Void
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(books) { book in
                    BookCard(book: book, onTap: { onBookTap(book) })
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
}

struct BookCard: View {
    let book: Book
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                AsyncImage(url: URL(string: book.coverImage ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.3))
                        .overlay(
                            Image(systemName: "book")
                                .font(.title)
                                .foregroundColor(.blue)
                        )
                }
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 5)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(book.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text(book.author)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    HStack {
                        HStack(spacing: 2) {
                            ForEach(0..<min(5, Int(book.rating))) { _ in
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                            }
                        }
                        
                        Spacer()
                        
                        Text("\(book.availableCopies)/\(book.totalCopies)")
                            .font(.caption2)
                            .foregroundColor(book.availableCopies > 0 ? .green : .red)
                    }
                    
                    Text(book.genre)
                        .font(.caption2)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                }
                .frame(height: 80, alignment: .top)
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DiscoveryBookDetailView: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @State private var showingBorrowSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    BookCoverSection(book: book)
                    
                    BookDetailsSection(book: book)
                    
                    ReviewsSection(book: book)
                    
                    ActionButtonsSection(book: book, showingBorrowSheet: $showingBorrowSheet)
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
                    HStack {
                        Button(action: {
                            
                        }) {
                            Image(systemName: "heart")
                                .foregroundColor(.red)
                        }
                        
                        Button(action: {
                            
                        }) {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingBorrowSheet) {
            BorrowSheet(book: book)
        }
    }
}

struct BookDetailsSection: View {
    let book: Book
    
    var body: some View {
        VStack(spacing: 15) {
            VStack(spacing: 8) {
                Text(book.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text("by \(book.author)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            HStack(spacing: 20) {
                VStack {
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < Int(book.rating) ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(index < Int(book.rating) ? .yellow : .gray)
                        }
                    }
                    Text("\(book.rating, specifier: "%.1f")")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack {
                    Text("\(book.availableCopies)")
                        .font(.headline)
                        .foregroundColor(book.availableCopies > 0 ? .green : .red)
                    Text("Available")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack {
                    Text("\(book.pageCount)")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Pages")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Text(book.description)
                .font(.body)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
            
            VStack(spacing: 10) {
                InfoRow(title: "ISBN", value: book.isbn)
                InfoRow(title: "Genre", value: book.genre)
                InfoRow(title: "Language", value: book.language)
                InfoRow(title: "Published", value: "\(book.publishedYear)")
                InfoRow(title: "Location", value: book.location)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ReviewsSection: View {
    let book: Book
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Reviews")
                .font(.headline)
                .foregroundColor(.white)
            
            if book.reviews.isEmpty {
                Text("No reviews yet. Be the first to review this book!")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .italic()
            } else {
                ForEach(book.reviews.prefix(3)) { review in
                    ReviewRow(review: review)
                }
                
                if book.reviews.count > 3 {
                    Button("See all reviews") {
                        
                    }
                    .foregroundColor(.blue)
                    .font(.caption)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ReviewRow: View {
    let review: Review
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 2) {
                    ForEach(0..<5) { index in
                        Image(systemName: index < review.rating ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundColor(index < review.rating ? .yellow : .gray)
                    }
                }
                
                Spacer()
                
                Text(review.timestamp, style: .date)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Text(review.comment)
                .font(.subheadline)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .background(Color.white.opacity(0.03))
        .cornerRadius(8)
    }
}

struct ActionButtonsSection: View {
    let book: Book
    @Binding var showingBorrowSheet: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            if book.availableCopies > 0 {
                Button(action: {
                    showingBorrowSheet = true
                }) {
                    HStack {
                        Image(systemName: "book.closed")
                        Text("Borrow Book")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(25)
                }
            } else {
                Button(action: {
                    
                }) {
                    HStack {
                        Image(systemName: "bell")
                        Text("Join Waitlist")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.orange)
                    .cornerRadius(25)
                }
            }
            
            Button(action: {
                
            }) {
                HStack {
                    Image(systemName: "bookmark")
                    Text("Add to Reading List")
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
    }
}

struct BorrowSheet: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @State private var borrowDate = Date()
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var isProcessing = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(spacing: 15) {
                    AsyncImage(url: URL(string: book.coverImage ?? "")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue.opacity(0.3))
                            .frame(height: 120)
                            .overlay(
                                Image(systemName: "book")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                            )
                    }
                    .frame(height: 120)
                    .cornerRadius(8)
                    
                    VStack(spacing: 5) {
                        Text(book.title)
                            .font(.headline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(book.author)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                
                VStack(spacing: 15) {
                    InfoRow(title: "Borrow Date", value: borrowDate, style: .date)
                    InfoRow(title: "Due Date", value: dueDate, style: .date)
                    InfoRow(title: "Duration", value: "14 days")
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
                
                Text("Please return the book by the due date to avoid late fees.")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                Button(action: {
                    isProcessing = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        isProcessing = false
                        dismiss()
                    }
                }) {
                    Text("Confirm Borrow")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue)
                        .cornerRadius(25)
                }
                .disabled(isProcessing)
                .opacity(isProcessing ? 0.6 : 1)
            }
            .padding()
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
        .overlay {
            if isProcessing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            }
        }
    }
}

#Preview {
    DiscoveryView()
        .preferredColorScheme(.dark)
}
