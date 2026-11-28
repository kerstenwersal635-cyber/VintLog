import SwiftUI
import SwiftData

struct AddAdditionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let batch: Batch

    @State private var kind: AdditionKind = .sulfite
    @State private var amount = 0.0
    @State private var unit = "g"
    @State private var date = Date()
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Kind", selection: $kind) {
                        ForEach(AdditionKind.allCases) { kind in
                            Label(kind.rawValue, systemImage: kind.symbol).tag(kind)
                        }
                    }
                    HStack {
                        Text("Amount")
                        Spacer()
                        TextField("0", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Picker("", selection: $unit) {
                            Text("g").tag("g")
                            Text("mL").tag("mL")
                            Text("tsp").tag("tsp")
                            Text("ppm").tag("ppm")
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Note") {
                    TextField("Optional", text: $note, axis: .vertical)
                }
            }
            .navigationTitle("New addition")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let addition = Addition(batchID: batch.id, date: date, kind: kind,
                                                amount: amount, unit: unit, note: note)
                        context.insert(addition)
                        dismiss()
                    }
                    .disabled(amount <= 0)
                }
            }
        }
    }
}
