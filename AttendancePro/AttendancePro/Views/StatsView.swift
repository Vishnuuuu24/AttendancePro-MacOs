//
//  StatsView.swift
//  AttendancePro
//
//  Created by Vishnu Vardhan on 28/2/26.
//


import SwiftUI
import SwiftData

struct StatsView: View {
    @Query(sort: \Course.name) private var courses: [Course]

    private var sortedByLowestActual: [Course] {
        courses.sorted { $0.actualPercent < $1.actualPercent }
    }

    private var totalHours: Int {
        courses.reduce(0) { $0 + $1.totalHours }
    }

    private var totalAttendedHours: Int {
        courses.reduce(0) { $0 + $1.attendedHours }
    }

    private var totalDutyLeave: Int {
        courses.reduce(0) { $0 + $1.dutyLeave }
    }

    private var overallActualPercent: Double {
        guard totalHours > 0 else { return 0 }
        return (Double(totalAttendedHours) / Double(totalHours)) * 100
    }

    private var overallWithDLPercent: Double {
        guard totalHours > 0 else { return 0 }
        return (Double(totalAttendedHours + totalDutyLeave) / Double(totalHours)) * 100
    }

    private var riskCoursesCount: Int {
        courses.filter { $0.actualPercent < 75 }.count
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                APHeaderBlock(
                    title: "Insights",
                    subtitle: "Track attendance health and subject-level risk",
                    icon: "chart.xyaxis.line"
                )

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 10)], spacing: 10) {
                    APMetricTile(title: "Total Hours", value: "\(totalHours)", symbol: "clock", tint: .blue)
                    APMetricTile(title: "Attended", value: "\(totalAttendedHours)", symbol: "checkmark.circle", tint: .green)
                    APMetricTile(title: "Duty Leave", value: "\(totalDutyLeave)", symbol: "person.badge.clock", tint: .orange)
                    APMetricTile(title: "At Risk", value: "\(riskCoursesCount)", symbol: "exclamationmark.triangle", tint: .red)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Overall Attendance (With DL)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text("\(overallWithDLPercent, specifier: "%.1f")%")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(APAttendanceStyle.color(for: overallWithDLPercent))

                    Text("\(totalAttendedHours + totalDutyLeave) / \(totalHours) hours")
                        .font(.body.weight(.medium))
                        .foregroundStyle(.secondary)

                    ProgressView(value: min(max(overallWithDLPercent, 0), 100), total: 100)
                        .tint(APAttendanceStyle.color(for: overallWithDLPercent))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .apPanel()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Actual Attendance")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text("\(overallActualPercent, specifier: "%.1f")%")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(APAttendanceStyle.color(for: overallActualPercent))

                    ProgressView(value: min(max(overallActualPercent, 0), 100), total: 100)
                        .tint(APAttendanceStyle.color(for: overallActualPercent))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .apPanel()

                APSectionTitle(title: "Subject Performance (Lowest → Highest)")

                if sortedByLowestActual.isEmpty {
                    Text("No courses available")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 12) {
                        ForEach(sortedByLowestActual) { course in
                            subjectRow(for: course)
                        }
                    }
                }
            }
            .padding()
        }
    }

    @ViewBuilder
    private func subjectRow(for course: Course) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(course.name)
                    .font(.body.weight(.semibold))
                    .lineLimit(2)
                Spacer()
                Text("\(course.overallPercent, specifier: "%.1f")%")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(APAttendanceStyle.color(for: course.overallPercent))
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Actual")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("\(course.actualPercent, specifier: "%.1f")%")
                        .font(.subheadline.weight(.semibold))

                    Spacer()

                    Text("With DL")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("\(course.overallPercent, specifier: "%.1f")%")
                        .font(.subheadline.weight(.semibold))
                }

                GeometryReader { proxy in
                    let width = proxy.size.width
                    let actualWidth = width * CGFloat(min(max(course.actualPercent, 0), 100) / 100)
                    let overallWidth = width * CGFloat(min(max(course.overallPercent, 0), 100) / 100)

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.secondary.opacity(0.15))
                        Capsule()
                            .fill(.blue.opacity(0.3))
                            .frame(width: overallWidth)
                        Capsule()
                            .fill(APAttendanceStyle.color(for: course.actualPercent))
                            .frame(width: actualWidth)
                    }
                }
                .frame(height: 12)
            }
        }
        .apPanel()
    }
}
