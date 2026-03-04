
//
//  UpdateView.swift
//  AttendancePro
//
//  Created by Vishnu Vardhan on 28/2/26.
//


import SwiftUI
import SwiftData

enum AttendanceStatus: String, CaseIterable, Identifiable {
    case attended = "Attended"
    case missed = "Missed"
    case suspended = "Suspended"

    var id: String { rawValue }
}

enum UpdateMode: String, CaseIterable, Identifiable {
    case scheduledDay = "Scheduled Day"
    case extraWorkingDay = "Extra Working Day"

    var id: String { rawValue }
}

struct UpdateView: View {
    @Query(sort: \Course.name) private var courses: [Course]
    @Query private var appStates: [AppState]
    @Environment(\.modelContext) private var context

    @State private var selectedMode: UpdateMode = .scheduledDay
    @State private var selectedWeekday: Weekday = .monday
    @State private var scheduledStatusByCourse: [PersistentIdentifier: AttendanceStatus] = [:]
    @State private var extraHoursByCourse: [PersistentIdentifier: Int] = [:]
    @State private var extraStatusByCourse: [PersistentIdentifier: AttendanceStatus] = [:]

    private var dayCourses: [(course: Course, scheduledHours: Int)] {
        courses.compactMap { course in
            let hours = course.schedule?.hours(for: selectedWeekday) ?? 0
            guard hours > 0 else { return nil }
            return (course, hours)
        }
    }

    private var submitDisabled: Bool {
        selectedMode == .scheduledDay ? dayCourses.isEmpty : courses.isEmpty
    }

    private var modeDescription: String {
        switch selectedMode {
        case .scheduledDay:
            return "Apply updates for all classes scheduled on the selected day."
        case .extraWorkingDay:
            return "Choose hours and status per course for an extra working day."
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                APHeaderBlock(
                    title: "Update Data",
                    subtitle: "Log attendance quickly with focused controls",
                    icon: "slider.horizontal.3"
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text("Update Mode")
                        .font(.title3.weight(.semibold))

                    Picker("Mode", selection: $selectedMode) {
                        ForEach(UpdateMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Day")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)

                        Picker("Weekday", selection: $selectedWeekday) {
                            ForEach(Weekday.allCases) { day in
                                Text(day.rawValue).tag(day)
                            }
                        }
                        .pickerStyle(.segmented)
                        .opacity(selectedMode == .scheduledDay ? 1 : 0.5)
                        .disabled(selectedMode != .scheduledDay)
                    }

                    Text(modeDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .apPanel()

                VStack(alignment: .leading, spacing: 10) {
                    if selectedMode == .scheduledDay && dayCourses.isEmpty {
                        ContentUnavailableView(
                            "No classes scheduled",
                            systemImage: "calendar.badge.exclamationmark",
                            description: Text("No classes are scheduled for \(selectedWeekday.rawValue). Choose another day to continue.")
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                    } else if selectedMode == .scheduledDay {
                        ForEach(dayCourses, id: \.course.persistentModelID) { entry in
                            scheduledRow(for: entry.course, hours: entry.scheduledHours)
                        }
                    } else {
                        ForEach(courses, id: \.persistentModelID) { course in
                            extraDayRow(for: course)
                        }
                    }
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedMode == .scheduledDay ? "Scheduled Day Update" : "Extra Working Day Update")
                        .font(.body.weight(.semibold))
                    Text(submitDisabled ? "Nothing to submit" : "Ready to apply attendance changes")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button("Submit Update") {
                    applyDayUpdate()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(submitDisabled)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(.white.opacity(0.08))
                    .frame(height: 1)
            }
        }
        .onAppear(perform: primeDefaults)
        .onChange(of: selectedWeekday) { _, _ in
            primeDefaults()
        }
        .onChange(of: selectedMode) { _, _ in
            primeDefaults()
        }
        .onChange(of: courses.count) { _, _ in
            primeDefaults()
        }
        .scrollContentBackground(.hidden)
    }

    private func scheduledRow(for course: Course, hours: Int) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(shortName(for: course.name))
                    .font(.body.weight(.semibold))

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                    Text("Scheduled \(hours)h")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Picker("Status", selection: scheduledStatusBinding(for: course)) {
                ForEach(AttendanceStatus.allCases) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(.menu)
            .frame(minWidth: 150)
            .tint(color(for: scheduledStatusByCourse[course.persistentModelID] ?? .attended))
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func extraDayRow(for course: Course) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(shortName(for: course.name))
                .font(.body.weight(.semibold))

            HStack(spacing: 14) {
                Stepper(
                    "Hours: \(extraHoursByCourse[course.persistentModelID] ?? 0)",
                    value: extraHoursBinding(for: course),
                    in: 0...8
                )

                Picker("Status", selection: extraStatusBinding(for: course)) {
                    ForEach(AttendanceStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.menu)
                .frame(minWidth: 150)
                .tint(color(for: extraStatusByCourse[course.persistentModelID] ?? .attended))
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func color(for status: AttendanceStatus) -> Color {
        switch status {
        case .attended:
            return .green
        case .missed:
            return .orange
        case .suspended:
            return .secondary
        }
    }

    private func scheduledStatusBinding(for course: Course) -> Binding<AttendanceStatus> {
        Binding(
            get: { scheduledStatusByCourse[course.persistentModelID] ?? .attended },
            set: { scheduledStatusByCourse[course.persistentModelID] = $0 }
        )
    }

    private func extraHoursBinding(for course: Course) -> Binding<Int> {
        Binding(
            get: { extraHoursByCourse[course.persistentModelID] ?? 0 },
            set: { extraHoursByCourse[course.persistentModelID] = $0 }
        )
    }

    private func extraStatusBinding(for course: Course) -> Binding<AttendanceStatus> {
        Binding(
            get: { extraStatusByCourse[course.persistentModelID] ?? .attended },
            set: { extraStatusByCourse[course.persistentModelID] = $0 }
        )
    }

    private func primeDefaults() {
        for entry in dayCourses {
            if scheduledStatusByCourse[entry.course.persistentModelID] == nil {
                scheduledStatusByCourse[entry.course.persistentModelID] = .attended
            }
        }

        for course in courses {
            if extraHoursByCourse[course.persistentModelID] == nil {
                extraHoursByCourse[course.persistentModelID] = 0
            }
            if extraStatusByCourse[course.persistentModelID] == nil {
                extraStatusByCourse[course.persistentModelID] = .attended
            }
        }
    }

    private func applyDayUpdate() {
        if selectedMode == .scheduledDay {
            for entry in dayCourses {
                let status = scheduledStatusByCourse[entry.course.persistentModelID] ?? .attended
                applyHours(to: entry.course, hours: entry.scheduledHours, status: status)
            }
        } else {
            for course in courses {
                let hours = extraHoursByCourse[course.persistentModelID] ?? 0
                guard hours > 0 else { continue }
                let status = extraStatusByCourse[course.persistentModelID] ?? .attended
                applyHours(to: course, hours: hours, status: status)
            }
        }

        if let state = appStates.first {
            state.lastAttendanceUpdateDate = .now
        } else {
            let state = AppState()
            state.lastAttendanceUpdateDate = .now
            context.insert(state)
        }

        try? context.save()
        primeDefaults()
    }

    private func applyHours(to course: Course, hours: Int, status: AttendanceStatus) {
        switch status {
        case .attended:
            course.totalHours += hours
            course.attendedHours += hours
        case .missed:
            course.totalHours += hours
        case .suspended:
            break
        }
    }

    private func shortName(for name: String) -> String {
        if let open = name.firstIndex(of: "("),
           let close = name.firstIndex(of: ")"),
           open < close {
            let title = name[..<open].trimmingCharacters(in: .whitespaces)
            let code = name[name.index(after: open)..<close].trimmingCharacters(in: .whitespaces)
            return "\(title) • \(code)"
        }
        return name
    }
}