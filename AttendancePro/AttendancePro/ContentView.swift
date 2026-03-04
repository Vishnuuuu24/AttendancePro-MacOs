import SwiftUI
import SwiftData

enum AppSection: String, CaseIterable, Identifiable {
    case dashboard
    case weeklySchedule
    case stats
    case update
    case admin

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard:
            return "Dashboard"
        case .weeklySchedule:
            return "Weekly Planner"
        case .stats:
            return "Insights"
        case .update:
            return "Update Data"
        case .admin:
            return "Admin Tools"
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard:
            return "rectangle.grid.2x2"
        case .weeklySchedule:
            return "calendar"
        case .stats:
            return "chart.line.uptrend.xyaxis"
        case .update:
            return "arrow.triangle.2.circlepath"
        case .admin:
            return "lock.shield"
        }
    }
}

struct ContentView: View {
    @State private var selection: AppSection? = .dashboard
    
    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                NavigationLink(value: section) {
                    Label(section.title, systemImage: section.systemImage)
                        .font(.body.weight(.semibold))
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("Attendance")
        } detail: {
            ZStack {
                APBackground()

                switch selection {
                case .dashboard:
                    DashboardView()
                case .weeklySchedule:
                    WeeklyScheduleView()
                case .stats:
                    StatsView()
                case .update:
                    UpdateView()
                case .admin:
                    AdminView()
                case .none:
                    ContentUnavailableView("Select a section", systemImage: "sidebar.left")
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 900, minHeight: 600)
    }
}
