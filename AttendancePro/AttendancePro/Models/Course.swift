//
//  Course.swift
//  AttendancePro
//
//  Created by Vishnu Vardhan on 28/2/26.
//


import Foundation
import SwiftData

private let dayMonthYearFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd-MM-yyyy"
    return formatter
}()

@Model
class Course {
    var name: String
    var totalHours: Int
    var attendedHours: Int
    var dutyLeave: Int
    @Relationship(deleteRule: .cascade, inverse: \CourseSchedule.course) var schedule: CourseSchedule?
    
    init(name: String,
         totalHours: Int = 0,
         attendedHours: Int = 0,
         dutyLeave: Int = 0,
         schedule: CourseSchedule? = nil) {
        self.name = name
        self.totalHours = totalHours
        self.attendedHours = attendedHours
        self.dutyLeave = dutyLeave
        self.schedule = schedule
    }
    
    var actualPercent: Double {
        guard totalHours > 0 else { return 0 }
        return (Double(attendedHours) / Double(totalHours)) * 100
    }
    
    var overallPercent: Double {
        guard totalHours > 0 else { return 0 }
        return (Double(attendedHours + dutyLeave) / Double(totalHours)) * 100
    }
    
    var neededFor75: Int {
        let required = Int(ceil(0.75 * Double(totalHours)))
        return max(0, required - attendedHours)
    }
}

@Model
final class AppState {
    var reportStartDate: Date
    var lastAttendanceUpdateDate: Date?
    var isAdminUnlocked: Bool
    var adminPin: String

    init(
        reportStartDate: Date = dayMonthYearFormatter.date(from: "07-01-2026") ?? .now,
        lastAttendanceUpdateDate: Date? = nil,
        isAdminUnlocked: Bool = false,
        adminPin: String = "2603"
    ) {
        self.reportStartDate = reportStartDate
        self.lastAttendanceUpdateDate = lastAttendanceUpdateDate
        self.isAdminUnlocked = isAdminUnlocked
        self.adminPin = adminPin
    }
}