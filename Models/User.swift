import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var studentId: String?
    var profileImage: String?
    var readingStreak: Int
    var totalBooksRead: Int
    var points: Int
    var level: String
    var badges: [Badge]
    var currentChallenges: [Challenge]
    var completedChallenges: [Challenge]
    var borrowedBooks: [BorrowedBook]
    var favoriteBooks: [Book]
    var readingHistory: [Book]
    var notifications: [Notification]
    
    init(name: String, email: String, studentId: String? = nil) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.studentId = studentId
        self.readingStreak = 0
        self.totalBooksRead = 0
        self.points = 0
        self.level = "Beginner"
        self.badges = []
        self.currentChallenges = []
        self.completedChallenges = []
        self.borrowedBooks = []
        self.favoriteBooks = []
        self.readingHistory = []
        self.notifications = []
    }
}

struct Badge: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let iconName: String
    let earnedDate: Date
    
    init(name: String, description: String, iconName: String) {
        self.id = UUID()
        self.name = name
        self.description = description
        self.iconName = iconName
        self.earnedDate = Date()
    }
}

struct Challenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let type: ChallengeType
    let targetValue: Int
    let currentValue: Int
    let pointsReward: Int
    let deadline: Date
    let iconName: String
    let isCompleted: Bool
    
    enum ChallengeType: String, CaseIterable, Codable {
        case readingStreak = "Reading Streak"
        case booksRead = "Books Read"
        case genreExplorer = "Genre Explorer"
        case reviewWriter = "Review Writer"
        case socialReader = "Social Reader"
        case earlyBird = "Early Bird"
        case nightOwl = "Night Owl"
        case speedReader = "Speed Reader"
    }
    
    init(title: String, description: String, type: ChallengeType, targetValue: Int, pointsReward: Int, deadline: Date, iconName: String) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.type = type
        self.targetValue = targetValue
        self.currentValue = 0
        self.pointsReward = pointsReward
        self.deadline = deadline
        self.iconName = iconName
        self.isCompleted = false
    }
}

struct Notification: Identifiable, Codable {
    let id: UUID
    let title: String
    let message: String
    let type: NotificationType
    let timestamp: Date
    let isRead: Bool
    
    enum NotificationType: String, CaseIterable, Codable {
        case dueDateReminder = "Due Date Reminder"
        case bookAvailable = "Book Available"
        case challengeCompleted = "Challenge Completed"
        case rewardEarned = "Reward Earned"
        case systemUpdate = "System Update"
    }
    
    init(title: String, message: String, type: NotificationType) {
        self.id = UUID()
        self.title = title
        self.message = message
        self.type = type
        self.timestamp = Date()
        self.isRead = false
    }
}
