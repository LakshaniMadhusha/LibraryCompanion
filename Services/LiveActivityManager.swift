import Foundation
import ActivityKit
import WidgetKit
import UIKit

class LiveActivityManager: ObservableObject {
    @Published var activeActivities: [String: Activity<LiveActivityAttributes>] = [:]
    
    func startDueDateReminder(book: BorrowedBook) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = LiveActivityAttributes(
            bookTitle: book.book.title,
            bookAuthor: book.book.author,
            dueDate: book.dueDate,
            bookCover: book.book.coverImage
        )
        
        let contentState = LiveActivityAttributes.ContentState(
            daysRemaining: daysBetween(Date(), and: book.dueDate),
            hoursRemaining: hoursBetween(Date(), and: book.dueDate),
            status: book.status,
            fine: book.fine
        )
        
        do {
            let activity = try Activity<LiveActivityAttributes>.request(
                attributes: attributes,
                contentState: contentState,
                pushType: nil
            )
            
            activeActivities[book.id.uuidString] = activity
            print("Live activity started for book: \(book.book.title)")
        } catch {
            print("Failed to start live activity: \(error)")
        }
    }
    
    func updateDueDateReminder(book: BorrowedBook) {
        guard let activity = activeActivities[book.id.uuidString] else { return }
        
        let contentState = LiveActivityAttributes.ContentState(
            daysRemaining: daysBetween(Date(), and: book.dueDate),
            hoursRemaining: hoursBetween(Date(), and: book.dueDate),
            status: book.status,
            fine: book.fine
        )
        
        Task {
            do {
                try await activity.update(using: contentState)
                print("Live activity updated for book: \(book.book.title)")
            } catch {
                print("Failed to update live activity: \(error)")
            }
        }
    }
    
    func endDueDateReminder(bookId: UUID) {
        guard let activity = activeActivities[bookId.uuidString] else { return }
        
        Task {
            do {
                try await activity.end(dismissalPolicy: .immediate)
                activeActivities.removeValue(forKey: bookId.uuidString)
                print("Live activity ended for book ID: \(bookId.uuidString)")
            } catch {
                print("Failed to end live activity: \(error)")
            }
        }
    }
    
    func startPickupTimer(reservation: BookReservation) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = LiveActivityAttributes(
            bookTitle: reservation.book.title,
            bookAuthor: reservation.book.author,
            dueDate: reservation.pickupDeadline,
            bookCover: reservation.book.coverImage
        )
        
        let contentState = LiveActivityAttributes.ContentState(
            daysRemaining: daysBetween(Date(), and: reservation.pickupDeadline),
            hoursRemaining: hoursBetween(Date(), and: reservation.pickupDeadline),
            status: .active,
            fine: 0.0
        )
        
        do {
            let activity = try Activity<LiveActivityAttributes>.request(
                attributes: attributes,
                contentState: contentState,
                pushType: nil
            )
            
            activeActivities["reservation_\(reservation.id.uuidString)"] = activity
            print("Live activity started for reservation: \(reservation.book.title)")
        } catch {
            print("Failed to start reservation live activity: \(error)")
        }
    }
    
    func updatePickupTimer(reservation: BookReservation) {
        let activityKey = "reservation_\(reservation.id.uuidString)"
        guard let activity = activeActivities[activityKey] else { return }
        
        let contentState = LiveActivityAttributes.ContentState(
            daysRemaining: daysBetween(Date(), and: reservation.pickupDeadline),
            hoursRemaining: hoursBetween(Date(), and: reservation.pickupDeadline),
            status: .active,
            fine: 0.0
        )
        
        Task {
            do {
                try await activity.update(using: contentState)
                print("Reservation live activity updated: \(reservation.book.title)")
            } catch {
                print("Failed to update reservation live activity: \(error)")
            }
        }
    }
    
    func endPickupTimer(reservationId: UUID) {
        let activityKey = "reservation_\(reservationId.uuidString)"
        guard let activity = activeActivities[activityKey] else { return }
        
        Task {
            do {
                try await activity.end(dismissalPolicy: .immediate)
                activeActivities.removeValue(forKey: activityKey)
                print("Reservation live activity ended: \(reservationId.uuidString)")
            } catch {
                print("Failed to end reservation live activity: \(error)")
            }
        }
    }
    
    private func daysBetween(_ startDate: Date, and endDate: Date) -> Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
    
    private func hoursBetween(_ startDate: Date, and endDate: Date) -> Int {
        Calendar.current.dateComponents([.hour], from: startDate, to: endDate).hour ?? 0
    }
}

struct LiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var daysRemaining: Int
        var hoursRemaining: Int
        var status: BorrowedBook.BorrowStatus
        var fine: Double
    }
    
    var bookTitle: String
    var bookAuthor: String
    var dueDate: Date
    var bookCover: String?
}

struct BookReservation {
    let id = UUID()
    let book: Book
    let pickupDeadline: Date
    let reservationDate: Date
    let userId: UUID
    
    init(book: Book, pickupDeadline: Date = Calendar.current.date(byAdding: .hour, value: 24, to: Date()) ?? Date(), userId: UUID) {
        self.book = book
        self.pickupDeadline = pickupDeadline
        self.reservationDate = Date()
        self.userId = userId
    }
}
