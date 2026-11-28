import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Batch.startedOn, order: .reverse) private var batches: [Batch]

    @State private var selection: Int = LaunchOptions.startTab
    @State private var seeded = false

    var body: some View {
        TabView(selection: $selection) {
            Group {
                if LaunchOptions.openFirstBatch, let first = batches.first {
                    NavigationStack {
                        BatchDetailView(batch: first)
                    }
                } else {
                    CellarView()
                }
            }
            .tabItem { Label("Cellar", systemImage: "shippingbox.fill") }
            .tag(0)

            LabView()
                .tabItem { Label("Lab", systemImage: "testtube.2") }
                .tag(1)

            DosesView()
                .tabItem { Label("Doses", systemImage: "function") }
                .tag(2)

            TasksView()
                .tabItem { Label("Tasks", systemImage: "checklist") }
                .tag(3)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(4)
        }
        .onAppear {
            guard !seeded else { return }
            seeded = true
            DemoSeed.seedIfNeeded(context)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [Batch.self, Reading.self, Addition.self, Task.self], inMemory: true)
}
