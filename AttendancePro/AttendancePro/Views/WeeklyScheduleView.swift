import SwiftUI
import SwiftData

struct WeeklyScheduleView: View {
    @Query(sort: \Course.name) private var courses: [Course]

    private struct DayTheme {
        let tint: Color
        let chipBackground: Color
    }

    private let dayThemes: [Weekday: DayTheme] = [
        .monday: DayTheme(tint: .blue, chipBackground: .blue.opacity(0.12)),
        .tuesday: DayTheme(tint: .indigo, chipBackground: .indigo.opacity(0.12)),
        .wednesday: DayTheme(tint: .teal, chipBackground: .teal.opacity(0.12)),
        .thursday: DayTheme(tint: .purple, chipBackground: .purple.opacity(0.12)),
        .friday: DayTheme(tint: .orange, chipBackground: .orange.opacity(0.12))
    ]

    private var scheduleByDay: [Weekday: [(course: Course, hours: Int)]] {
        Dictionary(uniqueKeysWithValues: Weekday.allCases.map { day in
            let entries = courses.compactMap { course -> (course: Course, hours: Int)? in
                let hours = course.schedule?.hours(for: day) ?? 0
                return hours > 0 ? (course, hours) : nil
            }
            return (day, entries)
        })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                APHeaderBlock(
                    title: "Weekly Planner",
                    subtitle: "See load distribution across weekdays",
                    icon: "calendar.badge.clock"
                )

                ForEach(Weekday.allCases) { day in
                    let entries = scheduleByDay[day] ?? []
                    let totalHours = entries.reduce(0) { $0 + $1.hours }
                    let theme = dayThemes[day] ?? DayTheme(tint: .accentColor, chipBackground: .accentColor.opacity(0.12))

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(day.rawValue, systemImage: symbol(for: day))
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(theme.tint)
                            Spacer()

                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                Text("\(totalHours)h")
                            }
                            .font(.caption.weight(.semibold))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.regularMaterial, in: Capsule())
                        }

                        if entries.isEmpty {
                            Text("No scheduled classes")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            VStack(spacing: 8) {
                                ForEach(entries, id: \.course.persistentModelID) { entry in
                                    HStack(spacing: 10) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(shortName(for: entry.course.name))
                                                .font(.body.weight(.semibold))
                                                .lineLimit(1)
                                            Text(entry.course.name)
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }

                                        Spacer()

                                        Text("\(entry.hours)h")
                                            .font(.callout.weight(.bold))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 5)
                                            .background(theme.chipBackground, in: Capsule())
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(theme.tint.opacity(0.28), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.10), radius: 14, y: 6)
                }
            }
            .padding()
        }
        .scrollContentBackground(.hidden)
    }

    private func symbol(for day: Weekday) -> String {
        switch day {
        case .monday:
            return "sun.max"
        case .tuesday:
            return "sun.haze"
        case .wednesday:
            return "sun.min"
        case .thursday:
            return "cloud.sun"
        case .friday:
            return "sparkles"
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
