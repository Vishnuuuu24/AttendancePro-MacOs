import SwiftUI
import SwiftData

@main
struct AttendanceProApp: App {
    let container: ModelContainer

    init() {
        let schema = Schema([
            Course.self,
            CourseSchedule.self,
            AppState.self,
            Item.self
        ])

        let storeURL = Self.storeURL()

        do {
            container = try Self.makeContainer(schema: schema, storeURL: storeURL)
        } catch {
            Self.deleteStoreFiles(at: storeURL)

            do {
                container = try Self.makeContainer(schema: schema, storeURL: storeURL)
            } catch {
                fatalError("Failed to initialize model container after recovery attempt: \(error)")
            }
        }

        let context = ModelContext(container)
        CanonicalDataService.syncCanonicalDataIfNeeded(context: context)
        CanonicalDataService.ensureAppState(context: context)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }

    private static func makeContainer(schema: Schema, storeURL: URL) throws -> ModelContainer {
        let modelConfiguration = ModelConfiguration(schema: schema, url: storeURL)
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
    }

    private static func storeURL() -> URL {
        let fileManager = FileManager.default
        let appSupportURL = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        return appSupportURL.appendingPathComponent("AttendancePro.store")
    }

    private static func deleteStoreFiles(at storeURL: URL) {
        let fileManager = FileManager.default
        let baseURL = storeURL.deletingPathExtension()

        let candidateURLs: [URL] = [
            storeURL,
            baseURL.appendingPathExtension("sqlite"),
            baseURL.appendingPathExtension("sqlite-shm"),
            baseURL.appendingPathExtension("sqlite-wal"),
            baseURL.appendingPathExtension("store"),
            baseURL.appendingPathExtension("store-shm"),
            baseURL.appendingPathExtension("store-wal")
        ]

        for url in candidateURLs {
            if fileManager.fileExists(atPath: url.path) {
                try? fileManager.removeItem(at: url)
            }
        }
    }
}
