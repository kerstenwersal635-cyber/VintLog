import SwiftUI
import SwiftData
import Charts

struct LabView: View {
    @Query(sort: \Batch.startedOn, order: .reverse) private var batches: [Batch]
    @Query private var allReadings: [Reading]

    @State private var selectedID: UUID?

    private var selected: Batch? {
        batches.first { $0.id == selectedID } ?? batches.first
    }

    private var readings: [Reading] {
        guard let selected else { return [] }
        return allReadings
            .filter { $0.batchID == selected.id }
            .sorted { $0.takenOn < $1.takenOn }
    }

    var body: some View {
        NavigationStack {
            Group {
                if batches.isEmpty {
                    ContentUnavailableView("No batches", systemImage: "flask",
                                           description: Text("Add a batch in Cellar to start logging."))
                } else {
                    List {
                        Section {
                            Picker("Batch", selection: Binding(
                                get: { selected?.id ?? batches[0].id },
                                set: { selectedID = $0 }
                            )) {
                                ForEach(batches) { batch in
                                    Text(batch.name).tag(batch.id)
                                }
                            }
                        }

                        if readings.count < 2 {
                            Section {
                                Text("Two or more readings are needed for a trend.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            Section("Gravity") {
                                Chart(readings) { reading in
                                    LineMark(x: .value("Date", reading.takenOn),
                                             y: .value("SG", reading.sg))
                                    .interpolationMethod(.catmullRom)
                                    PointMark(x: .value("Date", reading.takenOn),
                                              y: .value("SG", reading.sg))
                                }
                                .chartYScale(domain: 0.985...1.12)
                                .chartYAxis {
                                    AxisMarks(position: .leading, values: .automatic(desiredCount: 5))
                                }
                                .frame(height: 180)
                                .padding(.vertical, 6)
                            }

                            Section("Sugar left") {
                                Chart(readings) { reading in
                                    AreaMark(x: .value("Date", reading.takenOn),
                                             y: .value("Pot. ABV", reading.alcohol))
                                    .foregroundStyle(.linearGradient(
                                        colors: [.purple.opacity(0.45), .purple.opacity(0.05)],
                                        startPoint: .top, endPoint: .bottom))
                                    LineMark(x: .value("Date", reading.takenOn),
                                             y: .value("Pot. ABV", reading.alcohol))
                                    .foregroundStyle(.purple)
                                }
                                .frame(height: 160)
                                .padding(.vertical, 6)
                            }
                        }

                        Section("Readings") {
                            ForEach(readings.reversed()) { reading in
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(reading.takenOn.formatted(date: .abbreviated, time: .omitted))
                                            .font(.subheadline)
                                        Spacer()
                                        Text(String(format: "%.1f%%", reading.alcohol))
                                            .font(.caption.monospacedDigit())
                                    }
                                    Text("SG \(WineMath.sgText(reading.sg)) | pH \(WineMath.trim(reading.ph)) | TA \(WineMath.trim(reading.ta)) g/L")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Lab")
        }
    }
}
