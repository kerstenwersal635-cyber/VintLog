import SwiftUI
import SwiftData

struct CellarView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Batch.startedOn, order: .reverse) private var batches: [Batch]
    @Query private var readings: [Reading]

    @State private var showingNew = false
    @State private var search = ""

    private var filtered: [Batch] {
        guard !search.isEmpty else { return batches }
        return batches.filter {
            $0.name.localizedCaseInsensitiveContains(search) ||
            $0.fruit.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if batches.isEmpty {
                    ContentUnavailableView {
                        Label("No batches yet", systemImage: "shippingbox")
                    } description: {
                        Text("Add your first must and VintLog will track gravity, pH and doses for you.")
                    } actions: {
                        Button("New batch") { showingNew = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(filtered) { batch in
                            NavigationLink {
                                BatchDetailView(batch: batch)
                            } label: {
                                BatchRow(batch: batch, first: firstReading(for: batch), latest: latestReading(for: batch))
                            }
                        }
                        .onDelete(perform: delete)
                    }
                    .searchable(text: $search, prompt: "Name or fruit")
                }
            }
            .navigationTitle("Cellar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNew) {
                NewBatchView()
            }
        }
    }

    private func latestReading(for batch: Batch) -> Reading? {
        readings.filter { $0.batchID == batch.id }.max { $0.takenOn < $1.takenOn }
    }

    private func firstReading(for batch: Batch) -> Reading? {
        readings.filter { $0.batchID == batch.id }.min { $0.takenOn < $1.takenOn }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let batch = filtered[index]
            for reading in readings where reading.batchID == batch.id { context.delete(reading) }
            context.delete(batch)
        }
    }
}

struct BatchRow: View {
    let batch: Batch
    let first: Reading?
    let latest: Reading?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: batch.style.symbol)
                .font(.title3)
                .foregroundStyle(.purple)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(batch.name).font(.headline)
                Text("\(batch.fruit) | \(batch.style.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(batch.stageText)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if let latest {
                let abv = first.map { WineMath.alcohol(og: $0.sg, fg: latest.sg) } ?? 0
                VStack(alignment: .trailing, spacing: 2) {
                    Text(WineMath.sgText(latest.sg)).font(.subheadline.monospacedDigit())
                    Text(String(format: "%.1f%%", max(0, abv)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
