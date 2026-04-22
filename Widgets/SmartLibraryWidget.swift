import WidgetKit
import SwiftUI

struct SmartLibraryWidget: Widget {
    let kind: String = "SmartLibraryWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SmartLibraryProvider()) { entry in
            SmartLibraryWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Smart Library")
        .description("Track your borrowed books and reading progress")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct SmartLibraryEntry: TimelineEntry {
    let date: Date
    let borrowedBooks: [BorrowedBook]
    let readingStreak: Int
    let totalBooksRead: Int
    let points: Int
    let upcomingDue: BorrowedBook?
}

struct SmartLibraryProvider: TimelineProvider {
    func placeholder(in context: Context) -> SmartLibraryEntry {
        SmartLibraryEntry(
            date: Date(),
            borrowedBooks: [],
            readingStreak: 0,
            totalBooksRead: 0,
            points: 0,
            upcomingDue: nil
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (SmartLibraryEntry) -> ()) {
        let entry = SmartLibraryEntry(
            date: Date(),
            borrowedBooks: [],
            readingStreak: 5,
            totalBooksRead: 23,
            points: 450,
            upcomingDue: nil
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SmartLibraryEntry>) -> ()) {
        let currentDate = Date()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        
        let entry = SmartLibraryEntry(
            date: currentDate,
            borrowedBooks: [],
            readingStreak: 5,
            totalBooksRead: 23,
            points: 450,
            upcomingDue: nil
        )
        
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct SmartLibraryWidgetEntryView: View {
    var entry: SmartLibraryProvider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: SmartLibraryEntry
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "books.vertical.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(entry.readingStreak)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("day streak")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(entry.borrowedBooks.count)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("borrowed books")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if let upcoming = entry.upcomingDue {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Due Soon")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    
                    Text(upcoming.book.title)
                        .font(.caption)
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
            }
        }
        .padding()
        .background(Color.black)
    }
}

struct MediumWidgetView: View {
    let entry: SmartLibraryEntry
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "books.vertical.fill")
                        .foregroundColor(.blue)
                        .font(.title2)
                    
                    Text("Smart Library")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("\(entry.borrowedBooks.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("borrowed")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("\(entry.readingStreak)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                        
                        Text("day streak")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 8) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(entry.points)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("points")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(entry.totalBooksRead)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("total read")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color.black)
    }
}

struct LargeWidgetView: View {
    let entry: SmartLibraryEntry
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "books.vertical.fill")
                    .foregroundColor(.blue)
                    .font(.title)
                
                Text("Smart Library")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Text(entry.date, style: .time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(entry.borrowedBooks.count)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Borrowed")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 4) {
                    Text("\(entry.readingStreak)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text("Day Streak")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 4) {
                    Text("\(entry.points)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Points")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 4) {
                    Text("\(entry.totalBooksRead)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("Total Read")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            if let upcoming = entry.upcomingDue {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Due Soon")
                        .font(.headline)
                        .foregroundColor(.orange)
                    
                    HStack {
                        AsyncImage(url: URL(string: upcoming.book.coverImage ?? "")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.blue.opacity(0.3))
                        }
                        .frame(width: 30, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(upcoming.book.title)
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .lineLimit(1)
                            
                            Text("Due: \(upcoming.dueDate, style: .date)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.black)
    }
}

struct SmartLibraryWidget_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SmartLibraryWidgetEntryView(entry: SmartLibraryEntry(
                date: Date(),
                borrowedBooks: [],
                readingStreak: 5,
                totalBooksRead: 23,
                points: 450,
                upcomingDue: nil
            ))
            .previewContext(WidgetPreviewContext(family: .systemSmall))
            
            SmartLibraryWidgetEntryView(entry: SmartLibraryEntry(
                date: Date(),
                borrowedBooks: [],
                readingStreak: 5,
                totalBooksRead: 23,
                points: 450,
                upcomingDue: nil
            ))
            .previewContext(WidgetPreviewContext(family: .systemMedium))
            
            SmartLibraryWidgetEntryView(entry: SmartLibraryEntry(
                date: Date(),
                borrowedBooks: [],
                readingStreak: 5,
                totalBooksRead: 23,
                points: 450,
                upcomingDue: nil
            ))
            .previewContext(WidgetPreviewContext(family: .systemLarge))
        }
    }
}
