import Foundation
import SwiftData

enum CanonicalDataService {
    private struct CanonicalCourse {
        let name: String
        let totalHours: Int
        let attendedHours: Int
        let dutyLeave: Int
        let monday: Int
        let tuesday: Int
        let wednesday: Int
        let thursday: Int
        let friday: Int
    }

    private static let canonicalCourses: [CanonicalCourse] = [
        CanonicalCourse(name: "Aptitude for Employability ( APT4026 )", totalHours: 14, attendedHours: 11, dutyLeave: 0, monday: 0, tuesday: 0, wednesday: 0, thursday: 2, friday: 0),
        CanonicalCourse(name: "Natural Language Processing ( CAI2504 )", totalHours: 16, attendedHours: 15, dutyLeave: 0, monday: 1, tuesday: 1, wednesday: 1, thursday: 0, friday: 0),
        CanonicalCourse(name: "Natural Language Processing Lab ( CAI2505 )", totalHours: 16, attendedHours: 11, dutyLeave: 0, monday: 0, tuesday: 0, wednesday: 0, thursday: 0, friday: 2),
        CanonicalCourse(name: "Numerical Optimization in AI ( CAI2506 )", totalHours: 18, attendedHours: 15, dutyLeave: 0, monday: 1, tuesday: 0, wednesday: 1, thursday: 1, friday: 0),
        CanonicalCourse(name: "Reinforcement Learning ( CAI2507 )", totalHours: 14, attendedHours: 11, dutyLeave: 0, monday: 0, tuesday: 0, wednesday: 0, thursday: 1, friday: 1),
        CanonicalCourse(name: "Reinforcement Learning Lab ( CAI2508 )", totalHours: 10, attendedHours: 8, dutyLeave: 0, monday: 0, tuesday: 0, wednesday: 2, thursday: 0, friday: 0),
        CanonicalCourse(name: "Neural Networks and Fuzzy Logic ( CAI2512 )", totalHours: 18, attendedHours: 16, dutyLeave: 0, monday: 1, tuesday: 1, wednesday: 0, thursday: 0, friday: 1),
        CanonicalCourse(name: "Competitive Programming and Problem Solving ( CSE2274 )", totalHours: 24, attendedHours: 20, dutyLeave: 0, monday: 0, tuesday: 2, wednesday: 0, thursday: 0, friday: 2),
        CanonicalCourse(name: "Front-End Full Stack Development ( CSE3426 )", totalHours: 26, attendedHours: 21, dutyLeave: 0, monday: 1, tuesday: 0, wednesday: 1, thursday: 2, friday: 0),
        CanonicalCourse(name: "Java Full Stack Development ( CSE3427 )", totalHours: 22, attendedHours: 20, dutyLeave: 0, monday: 1, tuesday: 1, wednesday: 2, thursday: 0, friday: 0),
        CanonicalCourse(name: "Machine Vision for Robotics ( ECE3107 )", totalHours: 17, attendedHours: 16, dutyLeave: 0, monday: 1, tuesday: 1, wednesday: 0, thursday: 1, friday: 0),
        CanonicalCourse(name: "Indian Constitution ( LAW7601 )", totalHours: 4, attendedHours: 4, dutyLeave: 0, monday: 1, tuesday: 0, wednesday: 0, thursday: 0, friday: 0)
    ]

    static func syncCanonicalDataIfNeeded(context: ModelContext) {
        let existingCourses = (try? context.fetch(FetchDescriptor<Course>())) ?? []

        let canonicalNames = Set(canonicalCourses.map { $0.name })
        let existingNames = Set(existingCourses.map { $0.name })
        let needsReset = existingCourses.count != canonicalCourses.count || existingNames != canonicalNames

        guard needsReset else { return }

        resetToCanonicalDataset(context: context)
    }

    static func resetToCanonicalDataset(context: ModelContext) {
        let existingCourses = (try? context.fetch(FetchDescriptor<Course>())) ?? []
        let existingSchedules = (try? context.fetch(FetchDescriptor<CourseSchedule>())) ?? []

        for course in existingCourses {
            context.delete(course)
        }
        for schedule in existingSchedules {
            context.delete(schedule)
        }

        for entry in canonicalCourses {
            let schedule = CourseSchedule(
                monday: entry.monday,
                tuesday: entry.tuesday,
                wednesday: entry.wednesday,
                thursday: entry.thursday,
                friday: entry.friday
            )
            let course = Course(
                name: entry.name,
                totalHours: entry.totalHours,
                attendedHours: entry.attendedHours,
                dutyLeave: entry.dutyLeave,
                schedule: schedule
            )
            schedule.course = course
            context.insert(course)
        }

        try? context.save()
    }

    static func ensureAppState(context: ModelContext) {
        var descriptor = FetchDescriptor<AppState>()
        descriptor.fetchLimit = 1

        if ((try? context.fetch(descriptor)) ?? []).isEmpty {
            context.insert(AppState())
            try? context.save()
        }
    }
}
