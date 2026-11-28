import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Batch.startedOn, order: .reverse) private var batches: [Batch]

    @State private var selection: Int = LaunchOptions.startTab
    @State private var seeded = false
    @State private var tourStep = 0

    private var isTouring: Bool { LaunchOptions.autoTour != nil }

    private var activeTab: Int {
        guard isTouring else { return selection }
        return tourStep == 3 ? 0 : min(tourStep, 4)
    }

    private var showingDetail: Bool {
        if isTouring { return tourStep == 3 }
        return LaunchOptions.openFirstBatch
    }

    private func writeTourMarker(_ index: Int) {
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        try? "\(index)".write(to: dir.appendingPathComponent("tour.txt"), atomically: true, encoding: .utf8)
    }

    var body: some View {
        TabView(selection: Binding(get: { activeTab }, set: { selection = $0 })) {
            Group {
                if showingDetail, let first = batches.first {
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
        .task {
            guard let step = LaunchOptions.autoTour else { return }
            for index in 0...20 {
                tourStep = index
                writeTourMarker(index)
                try? await _Concurrency.Task.sleep(nanoseconds: UInt64(step * 1_000_000_000))
            }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [Batch.self, Reading.self, Addition.self, Task.self], inMemory: true)
}
