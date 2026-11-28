import SwiftUI
import SwiftData

@main
struct VintLogApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Batch.self, Reading.self, Addition.self, Task.self])
    }
}
