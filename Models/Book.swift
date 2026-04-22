import Foundation

struct Book: Identifiable, Codable {
    let id: UUID
    let title: String
    let author: String
    let isbn: String
    let genre: String
    let description: String
    let coverImage: String?
    let publishedYear: Int
    let pageCount: Int
    let language: String
    let rating: Double
    let availableCopies: Int
    let totalCopies: Int
    let location: String
    let tags: [String]
    let reviews: [Review]
    
    init(title: String, author: String, isbn: String, genre: String, description: String, 
         coverImage: String? = nil, publishedYear: Int, pageCount: Int, language: String = "English",
         rating: Double = 0.0, availableCopies: Int = 1, totalCopies: Int = 1, 
         location: String = "Main Library", tags: [String] = []) {
        self.id = UUID()
        self.title = title
        self.author = author
        self.isbn = isbn
        self.genre = genre
        self.description = description
        self.coverImage = coverImage
        self.publishedYear = publishedYear
        self.pageCount = pageCount
        self.language = language
        self.rating = rating
        self.availableCopies = availableCopies
        self.totalCopies = totalCopies
        self.location = location
        self.tags = tags
        self.reviews = []
    }
}

struct BorrowedBook: Identifiable, Codable {
    let id: UUID
    let book: Book
    let borrowDate: Date
    let dueDate: Date
    let returnDate: Date?
    let renewalCount: Int
    let fine: Double
    let status: BorrowStatus
    
    enum BorrowStatus: String, CaseIterable, Codable {
        case active = "Active"
        case returned = "Returned"
        case overdue = "Overdue"
        case renewed = "Renewed"
    }
    
    init(book: Book, borrowDate: Date = Date(), dueDate: Date = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()) {
        self.id = UUID()
        self.book = book
        self.borrowDate = borrowDate
        self.dueDate = dueDate
        self.returnDate = nil
        self.renewalCount = 0
        self.fine = 0.0
        self.status = .active
    }
}

struct Review: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let bookId: UUID
    let rating: Int
    let comment: String
    let timestamp: Date
    let isVerified: Bool
    
    init(userId: UUID, bookId: UUID, rating: Int, comment: String) {
        self.id = UUID()
        self.userId = userId
        self.bookId = bookId
        self.rating = rating
        self.comment = comment
        self.timestamp = Date()
        self.isVerified = false
    }
}
