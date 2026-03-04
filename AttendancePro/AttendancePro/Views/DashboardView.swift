//
//  DashboardView.swift
//  AttendancePro
//
//  Created by Vishnu Vardhan on 28/2/26.
//


import SwiftUI
import SwiftData

struct DashboardMetadata {
    let studentName: String
    let department: String
    let term: String
    let rollNo: String
    let registrationNo: String
    let batch: String

    static let `default` = DashboardMetadata(
        studentName: "VISHNU VARDHAN PANCHUMARTHI",
        department: "CSE",
        term: "S6",
        rollNo: "20231CAI03",
        registrationNo: "-",
        batch: "2023CAI"
    )
}

struct DashboardView: View {
    @Query(sort: \Course.name) private var courses: [Course]
    @Query private var appStates: [AppState]
    private let metadata = DashboardMetadata.default
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter
    }()

    private var activeAppState: AppState? {
        appStates.first
    }

    private var dateRangeText: String {
        let startDate = activeAppState?.reportStartDate ?? (dateFormatter.date(from: "07-01-2026") ?? .now)
        let endDate = activeAppState?.lastAttendanceUpdateDate ?? .now
        return "\(dateFormatter.string(from: startDate)) to \(dateFormatter.string(from: endDate))"
    }

    private var totalHours: Int {
        courses.reduce(0) { $0 + $1.totalHours }
    }

    private var attendedHours: Int {
        courses.reduce(0) { $0 + $1.attendedHours }
    }

    private var dutyLeaveHours: Int {
        courses.reduce(0) { $0 + $1.dutyLeave }
    }

    private var overallPercent: Double {
        guard totalHours > 0 else { return 0 }
        return (Double(attendedHours + dutyLeaveHours) / Double(totalHours)) * 100
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                APHeaderBlock(
                    title: "Attendance Overview",
                    subtitle: metadata.studentName,
                    icon: "sparkles.rectangle.stack"
                )

                VStack(alignment: .leading, spacing: 14) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 165), spacing: 10)], spacing: 10) {
                        APMetricTile(title: "Courses", value: "\(courses.count)", symbol: "books.vertical", tint: .blue)
                        APMetricTile(title: "Overall", value: String(format: "%.1f%%", overallPercent), symbol: "chart.line.uptrend.xyaxis", tint: APAttendanceStyle.color(for: overallPercent))
                        APMetricTile(title: "Attended", value: "\(attendedHours)", symbol: "checkmark.circle", tint: .green)
                        APMetricTile(title: "Duty Leave", value: "\(dutyLeaveHours)", symbol: "person.badge.clock", tint: .orange)
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 7) {
                        LabeledContent("Department", value: metadata.department)
                        LabeledContent("Term", value: metadata.term)
                        LabeledContent("Date Range", value: dateRangeText)
                        LabeledContent("Roll No", value: metadata.rollNo)
                        LabeledContent("Registration No", value: metadata.registrationNo)
                        LabeledContent("Batch", value: metadata.batch)
                    }
                    .font(.body)
                }
                .apPanel()

                if courses.isEmpty {
                    ContentUnavailableView("No courses available", systemImage: "tray", description: Text("Add or import courses to view attendance details."))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        APSectionTitle(title: "Course Summary")

                        ForEach(courses) { course in
                            courseCard(for: course)
                        }
                    }
                }
            }
            .padding()
        }
        .scrollContentBackground(.hidden)
    }

    private func courseCard(for course: Course) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(course.name)
                    .font(.title3.weight(.semibold))
                    .lineLimit(2)
                Spacer()
                Text("\(course.overallPercent, specifier: "%.1f")%")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(APAttendanceStyle.color(for: course.overallPercent))
            }

            HStack(spacing: 10) {
                metricCapsule(label: "TH", value: course.totalHours, icon: "calendar.badge.clock")
                metricCapsule(label: "AH", value: course.attendedHours, icon: "checkmark.seal")
                metricCapsule(label: "DL", value: course.dutyLeave, icon: "figure.walk.motion")
            }

            VStack(alignment: .leading, spacing: 6) {
                ProgressView(value: min(max(course.actualPercent, 0), 100), total: 100)
                    .tint(APAttendanceStyle.color(for: course.actualPercent))
                    .scaleEffect(x: 1, y: 1.35, anchor: .center)

                HStack {
                    Text("Actual")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("\(course.actualPercent, specifier: "%.1f")%")
                        .font(.subheadline.weight(.semibold))

                    Spacer()

                    Text("Need for 75%")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("\(course.neededFor75)")
                        .font(.subheadline.weight(.semibold))
                }

                HStack {
                    Text("Can skip (still 75%)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(skippableClasses(for: course))")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                }
            }
        }
        .apPanel()
    }

    private func skippableClasses(for course: Course) -> Int {
        guard course.totalHours > 0 else { return 0 }
        let creditedHours = Double(course.attendedHours + course.dutyLeave)
        let maxAllowedTotal = creditedHours / 0.75
        return max(0, Int(floor(maxAllowedTotal - Double(course.totalHours))))
    }

    private func metricCapsule(label: String, value: Int, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.callout)
                .foregroundStyle(.secondary)
            Text("\(label): \(value)")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.thinMaterial, in: Capsule())
    }
}