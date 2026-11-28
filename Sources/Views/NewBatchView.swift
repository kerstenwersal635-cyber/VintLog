import SwiftUI
import SwiftData

struct NewBatchView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var fruit = ""
    @State private var style: WineStyle = .red
    @State private var volume = 23.0
    @State private var startedOn = Date()
    @State private var yeast = ""
    @State private var targetABV = 13.5

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && volume > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Must") {
                    TextField("Batch name", text: $name)
                    TextField("Fruit or varietal", text: $fruit)
                    Picker("Style", selection: $style) {
                        ForEach(WineStyle.allCases) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }
                    .onChange(of: style) { _, newValue in
                        targetABV = newValue.defaultTargetABV
                    }
                }

                Section("Volume") {
                    HStack {
                        Text("Liters")
                        Spacer()
                        TextField("23", value: $volume, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Fermentation") {
                    TextField("Yeast strain", text: $yeast)
                    DatePicker("Started", selection: $startedOn, displayedComponents: .date)
                    HStack {
                        Text("Target ABV")
                        Spacer()
                        TextField("13.5", value: $targetABV, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("%")
                    }
                }
            }
            .navigationTitle("New batch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        let batch = Batch(name: name, fruit: fruit, style: style, stage: .primary,
                          volumeLiters: volume, startedOn: startedOn, yeast: yeast,
                          targetABV: targetABV)
        context.insert(batch)
        dismiss()
    }
}
