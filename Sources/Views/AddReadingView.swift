import SwiftUI
import SwiftData

struct AddReadingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let batch: Batch

    @State private var takenOn = Date()
    @State private var sg = 1.090
    @State private var ph = 3.5
    @State private var ta = 6.5
    @State private var tempC = 20.0
    @State private var note = ""

    private var preview: String {
        let brix = WineMath.brix(fromSG: sg)
        return String(format: "%.1f Brix | %.1f%% potential", brix, WineMath.potentialAlcohol(brix: brix))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Measurement") {
                    DatePicker("Taken", selection: $takenOn, displayedComponents: .date)
                    HStack {
                        Text("Specific gravity")
                        Spacer()
                        TextField("1.090", value: $sg, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Text(preview).font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Text("pH")
                        Spacer()
                        TextField("3.5", value: $ph, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Titratable acidity")
                        Spacer()
                        TextField("6.5", value: $ta, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("g/L")
                    }
                    HStack {
                        Text("Temperature")
                        Spacer()
                        TextField("20", value: $tempC, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("C")
                    }
                }

                Section("Note") {
                    TextField("Optional", text: $note, axis: .vertical)
                }
            }
            .navigationTitle("New reading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let reading = Reading(batchID: batch.id, takenOn: takenOn, sg: sg, ph: ph,
                                              ta: ta, tempC: tempC, note: note)
                        context.insert(reading)
                        dismiss()
                    }
                    .disabled(sg <= 1.0)
                }
            }
        }
    }
}
