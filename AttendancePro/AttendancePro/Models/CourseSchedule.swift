import Foundation
import SwiftData

enum Weekday: String, CaseIterable, Identifiable {
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"

    var id: String { rawValue }
}

@Model
final class CourseSchedule {
    var monday: Int
    var tuesday: Int
    var wednesday: Int
    var thursday: Int
    var friday: Int

    var course: Course?

    init(
        monday: Int = 0,
        tuesday: Int = 0,
        wednesday: Int = 0,
        thursday: Int = 0,
        friday: Int = 0
    ) {
        self.monday = monday
        self.tuesday = tuesday
        self.wednesday = wednesday
        self.thursday = thursday
        self.friday = friday
    }

    func hours(for day: Weekday) -> Int {
        switch day {
        case .monday:
            return monday
        case .tuesday:
            return tuesday
        case .wednesday:
            return wednesday
        case .thursday:
            return thursday
        case .friday:
            return friday
        }
    }
}