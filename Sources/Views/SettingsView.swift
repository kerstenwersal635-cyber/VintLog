import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var batches: [Batch]
    @Query private var readings: [Reading]
    @Query private var additions: [Addition]
    @Query private var tasks: [Task]

    @State private var exportURL: URL?
    @State private var showingShare = false

    private var version: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Library") {
                    LabeledContent("Batches", value: "\(batches.count)")
                    LabeledContent("Readings", value: "\(readings.count)")
                    LabeledContent("Additions", value: "\(additions.count)")
                    LabeledContent("Tasks", value: "\(tasks.count)")
                }

                Section("Export") {
                    Button {
                        if let url = CSV.write(batches: batches, readings: readings) {
                            exportURL = url
                            showingShare = true
                        }
                    } label: {
                        Label("Share CSV", systemImage: "square.and.arrow.up")
                    }
                    .disabled(readings.isEmpty)
                    Text("One row per reading, with batch, style, stage and volume repeated.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Privacy") {
                    Text("VintLog stores everything on this device. There is no account, no network access and no third-party SDK. Readings never leave the phone unless you export them.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("About") {
                    LabeledContent("Version", value: version)
                    Link("Support", destination: URL(string: "https://luebberspobre494-commits.github.io/VintLog/support.html")!)
                    Link("Privacy policy", destination: URL(string: "https://luebberspobre494-commits.github.io/VintLog/privacy.html")!)
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingShare) {
                if let exportURL {
                    ShareSheet(items: [exportURL])
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
