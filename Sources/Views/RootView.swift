import SwiftUI
import SwiftData

struct RootView: View {
    var body: some View {
        TabView {
            CellarView()
                .tabItem { Label("Cellar", systemImage: "shippingbox.fill") }
            LabView()
                .tabItem { Label("Lab", systemImage: "testtube.2") }
            DosesView()
                .tabItem { Label("Doses", systemImage: "function") }
            TasksView()
                .tabItem { Label("Tasks", systemImage: "checklist") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [Batch.self, Reading.self, Addition.self, Task.self], inMemory: true)
}
