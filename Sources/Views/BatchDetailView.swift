import SwiftUI
import SwiftData

struct BatchDetailView: View {
    @Environment(\.modelContext) private var context
    let batch: Batch

    @Query private var allReadings: [Reading]
    @Query private var allAdditions: [Addition]
    @Query private var allTasks: [Task]

    @State private var showingReading = false
    @State private var showingAddition = false

    private var readings: [Reading] {
        allReadings.filter { $0.batchID == batch.id }.sorted { $0.takenOn > $1.takenOn }
    }
    private var additions: [Addition] {
        allAdditions.filter { $0.batchID == batch.id }.sorted { $0.date > $1.date }
    }
    private var tasks: [Task] {
        allTasks.filter { $0.batchID == batch.id }.sorted { $0.dueOn < $1.dueOn }
    }
    private var latest: Reading? { readings.first }

    var body: some View {
        List {
            Section {
                LabeledContent("Fruit", value: batch.fruit)
                LabeledContent("Style", value: batch.style.rawValue)
                LabeledContent("Volume", value: "\(WineMath.trim(batch.volumeLiters, places: 1)) L")
                LabeledContent("Started", value: batch.startedOn.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Yeast", value: batch.yeast.isEmpty ? "-" : batch.yeast)
                Picker("Stage", selection: Binding(
                    get: { batch.stage },
                    set: { batch.stageRaw = $0.rawValue }
                )) {
                    ForEach(BatchStage.allCases) { stage in
                        Text(stage.rawValue).tag(stage)
                    }
                }
            } header: {
                Text("Batch")
            }

            if let latest {
                Section {
                    HStack(spacing: 18) {
                        metric("SG", WineMath.sgText(latest.sg))
                        metric("Brix", WineMath.trim(latest.brix, places: 1))
                        metric("Pot. ABV", String(format: "%.1f%%", latest.alcohol))
                        metric("pH", WineMath.trim(latest.ph))
                    }
                    let warning = WineMath.warning(sg: latest.sg, ph: latest.ph)
                    if warning != .none {
                        Label(warning.rawValue, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                } header: {
                    Text("Latest reading")
                }
            }

            Section {
                Button {
                    showingReading = true
                } label: {
                    Label("Add reading", systemImage: "plus.circle.fill")
                }
                Button {
                    showingAddition = true
                } label: {
                    Label("Add addition", systemImage: "plus.circle.fill")
                }
            }

            if !readings.isEmpty {
                Section("Readings") {
                    ForEach(readings) { reading in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(reading.takenOn.formatted(date: .abbreviated, time: .omitted))
                                    .font(.subheadline)
                                Text("SG \(WineMath.sgText(reading.sg)) | pH \(WineMath.trim(reading.ph))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(String(format: "%.1f%%", reading.alcohol))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(readings[index]) }
                    }
                }
            }

            if !additions.isEmpty {
                Section("Additions") {
                    ForEach(additions) { addition in
                        HStack {
                            Image(systemName: addition.kind.symbol)
                                .foregroundStyle(.purple)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(addition.kind.rawValue).font(.subheadline)
                                Text(addition.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(addition.amountText).font(.subheadline.monospacedDigit())
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(additions[index]) }
                    }
                }
            }

            if !tasks.isEmpty {
                Section("Tasks") {
                    ForEach(tasks) { task in
                        HStack {
                            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(task.isDone ? .green : .secondary)
                                .onTapGesture { task.isDone.toggle() }
                            Text(task.title)
                                .strikethrough(task.isDone)
                            Spacer()
                            Text(task.dueOn.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(task.isDue ? .orange : .secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(batch.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingReading) { AddReadingView(batch: batch) }
        .sheet(isPresented: $showingAddition) { AddAdditionView(batch: batch) }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.monospacedDigit())
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
