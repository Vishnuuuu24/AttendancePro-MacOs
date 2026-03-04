import SwiftUI
import SwiftData
import LocalAuthentication

struct AdminView: View {
    @Query(sort: \Course.name) private var courses: [Course]
    @Query private var appStates: [AppState]
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    @State private var enteredPin = ""
    @State private var pinErrorMessage: String?
    @State private var showResetConfirmation = false
    @State private var isBiometricAvailable = false
    @State private var hasAttemptedAutoBiometric = false

    private var appState: AppState? {
        appStates.first
    }

    private var isUnlocked: Bool {
        appState?.isAdminUnlocked ?? false
    }

    var body: some View {
        Group {
            if isUnlocked {
                unlockedView
            } else {
                lockedView
            }
        }
        .confirmationDialog(
            "Reset dataset?",
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset to Canonical Dataset", role: .destructive) {
                CanonicalDataService.resetToCanonicalDataset(context: context)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will overwrite all current course values and weekly schedules.")
        }
        .onAppear {
            ensureAppState()
            refreshBiometricAvailability()
            attemptAutomaticBiometricUnlockIfNeeded()
        }
        .onDisappear {
            lockAdmin()
            hasAttemptedAutoBiometric = false
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                refreshBiometricAvailability()
                attemptAutomaticBiometricUnlockIfNeeded()
            case .inactive, .background:
                lockAdmin()
                hasAttemptedAutoBiometric = false
            @unknown default:
                break
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isUnlocked {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Admin session active")
                            .font(.subheadline.weight(.semibold))
                        Text("Save updates before locking admin tools.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button("Reset Dataset", role: .destructive) {
                        showResetConfirmation = true
                    }
                    .buttonStyle(.bordered)

                    Button("Save Changes") {
                        try? context.save()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(.thinMaterial)
            }
        }
    }

    private var lockedView: some View {
        VStack(spacing: 20) {
            APHeaderBlock(
                title: "Admin Tools",
                subtitle: "Protected controls for datasets and schedules",
                icon: "lock.shield"
            )

            VStack(spacing: 10) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.tint)

                Text("Enter your PIN or use Touch ID to access protected attendance controls.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 10) {
                SecureField("Enter PIN", text: $enteredPin)
                    .textFieldStyle(.roundedBorder)

                if let pinErrorMessage {
                    Text(pinErrorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                HStack(spacing: 10) {
                    Button("Unlock") {
                        unlockAdmin()
                    }
                    .buttonStyle(.borderedProminent)

                    if isBiometricAvailable {
                        Button("Use Touch ID") {
                            unlockAdminWithBiometrics(triggeredAutomatically: false)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .frame(maxWidth: 320)
            .frame(maxWidth: .infinity)
            .apPanel()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var unlockedView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Admin Tools")
                            .font(.title.weight(.bold))
                        Text("Manage course totals and weekly schedule safely.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button("Lock") {
                        lockAdmin()
                    }
                    .buttonStyle(.bordered)
                }
                .apPanel()

                if courses.isEmpty {
                    ContentUnavailableView(
                        "No courses available",
                        systemImage: "tray",
                        description: Text("Add or import courses to edit admin values.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                } else {
                    VStack(spacing: 12) {
                        ForEach(courses) { course in
                            courseEditorCard(for: course)
                        }
                    }
                }
            }
            .padding()
        }
        .scrollContentBackground(.hidden)
    }

    private func courseEditorCard(for course: Course) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(course.name)
                .font(.title3.weight(.semibold))

            HStack(spacing: 12) {
                metricStepper(title: "Total Hours", value: courseBinding(for: course, keyPath: \.totalHours), displayedValue: course.totalHours)
                metricStepper(title: "Attended Hours", value: courseBinding(for: course, keyPath: \.attendedHours), displayedValue: course.attendedHours)
                metricStepper(title: "Duty Leave", value: courseBinding(for: course, keyPath: \.dutyLeave), displayedValue: course.dutyLeave)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Weekly Hours")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    scheduleStepper(course: course, title: "Mon", day: \.monday)
                    scheduleStepper(course: course, title: "Tue", day: \.tuesday)
                    scheduleStepper(course: course, title: "Wed", day: \.wednesday)
                    scheduleStepper(course: course, title: "Thu", day: \.thursday)
                    scheduleStepper(course: course, title: "Fri", day: \.friday)
                }
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func metricStepper(title: String, value: Binding<Int>, displayedValue: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            Stepper("\(displayedValue)", value: value, in: 0...500)
                .font(.body.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scheduleStepper(course: Course, title: String, day: ReferenceWritableKeyPath<CourseSchedule, Int>) -> some View {
        Stepper(
            "\(title): \(scheduleValue(for: course, day: day))",
            value: scheduleBinding(for: course, day: day),
            in: 0...8
        )
        .font(.callout.weight(.medium))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scheduleValue(for course: Course, day: ReferenceWritableKeyPath<CourseSchedule, Int>) -> Int {
        course.schedule?[keyPath: day] ?? 0
    }

    private func courseBinding(for course: Course, keyPath: ReferenceWritableKeyPath<Course, Int>) -> Binding<Int> {
        Binding(
            get: {
                course[keyPath: keyPath]
            },
            set: { newValue in
                course[keyPath: keyPath] = newValue
            }
        )
    }

    private func scheduleBinding(for course: Course, day: ReferenceWritableKeyPath<CourseSchedule, Int>) -> Binding<Int> {
        Binding(
            get: {
                course.schedule?[keyPath: day] ?? 0
            },
            set: { newValue in
                let schedule = ensureSchedule(for: course)
                schedule[keyPath: day] = newValue
            }
        )
    }

    private func ensureSchedule(for course: Course) -> CourseSchedule {
        if let schedule = course.schedule {
            return schedule
        }
        let schedule = CourseSchedule()
        schedule.course = course
        course.schedule = schedule
        context.insert(schedule)
        return schedule
    }

    private func ensureAppState() {
        CanonicalDataService.ensureAppState(context: context)
    }

    private func unlockAdmin() {
        ensureAppState()
        guard let state = appStates.first else { return }

        if enteredPin == state.adminPin {
            state.isAdminUnlocked = true
            pinErrorMessage = nil
            enteredPin = ""
            try? context.save()
        } else {
            pinErrorMessage = "Incorrect PIN"
        }
    }

    private func refreshBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        isBiometricAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    private func attemptAutomaticBiometricUnlockIfNeeded() {
        guard !isUnlocked else { return }
        guard isBiometricAvailable else { return }
        guard !hasAttemptedAutoBiometric else { return }

        hasAttemptedAutoBiometric = true
        unlockAdminWithBiometrics(triggeredAutomatically: true)
    }

    private func unlockAdminWithBiometrics(triggeredAutomatically: Bool) {
        let authContext = LAContext()
        var error: NSError?

        guard authContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            Task { @MainActor in
                pinErrorMessage = "Touch ID isn’t available right now. Use your PIN to continue."
                isBiometricAvailable = false
            }
            return
        }

        authContext.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Unlock admin settings"
        ) { success, evaluateError in
            Task { @MainActor in
                if success {
                    ensureAppState()
                    appStates.first?.isAdminUnlocked = true
                    pinErrorMessage = nil
                    enteredPin = ""
                    try? context.save()
                } else {
                    let fallbackMessage = "Touch ID failed. Use your PIN to continue."
                    if let evaluateError = evaluateError as? LAError {
                        switch evaluateError.code {
                        case .userCancel, .appCancel, .systemCancel:
                            pinErrorMessage = triggeredAutomatically ? nil : "Touch ID was canceled. Use your PIN to continue."
                        case .biometryLockout:
                            pinErrorMessage = "Touch ID is locked. Use your PIN to continue."
                        case .biometryNotAvailable, .biometryNotEnrolled:
                            pinErrorMessage = "Touch ID isn’t available right now. Use your PIN to continue."
                            isBiometricAvailable = false
                        default:
                            pinErrorMessage = fallbackMessage
                        }
                    } else {
                        pinErrorMessage = fallbackMessage
                    }
                }
            }
        }
    }

    private func lockAdmin() {
        ensureAppState()
        appStates.first?.isAdminUnlocked = false
        enteredPin = ""
        pinErrorMessage = nil
        try? context.save()
    }
}
