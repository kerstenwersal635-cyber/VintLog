import SwiftUI

struct DosesView: View {
    @State private var sulfiteMode = 0
    @State private var volume = 20.0
    @State private var ph = 3.5
    @State private var freeSO2 = 20.0
    @State private var targetMolecular = 0.8

    @State private var yanTarget = 200.0
    @State private var yanCurrent = 120.0

    @State private var gravityNow = 1.060
    @State private var abvTarget = 13.0

    private var sulfiteResult: (title: String, value: String, detail: String) {
        if sulfiteMode == 0 {
            let molecular = WineMath.molecularSO2(free: freeSO2, ph: ph)
            let grams = WineMath.kmetaGrams(ppm: freeSO2, liters: volume)
            return ("Molecular SO2", String(format: "%.2f ppm", molecular),
                    "You need about \(WineMath.trim(grams, places: 1)) g KMBS to add \(WineMath.trim(freeSO2, places: 0)) ppm free SO2.")
        } else {
            let free = WineMath.freeSO2(targetMolecular: targetMolecular, ph: ph)
            let grams = WineMath.kmetaGrams(ppm: free, liters: volume)
            return ("Target free SO2", String(format: "%.0f ppm", free),
                    "About \(WineMath.trim(grams, places: 1)) g KMBS gets you to \(WineMath.trim(targetMolecular, places: 2)) ppm molecular.")
        }
    }

    private var yanResult: (title: String, value: String, detail: String) {
        let shortfall = WineMath.yanShortfall(target: yanTarget, current: yanCurrent)
        let grams = WineMath.dapGrams(yanNeeded: shortfall, liters: volume)
        return ("YAN shortfall", String(format: "%.0f ppm", shortfall),
                "About \(WineMath.trim(grams, places: 1)) g DAP to close the gap.")
    }

    private var chaptalResult: (title: String, value: String, detail: String) {
        let abvNow = WineMath.alcohol(og: gravityNow, fg: 0.996)
        let grams = WineMath.sugarToReach(targetABV: abvTarget, currentABV: abvNow, liters: volume)
        return ("Sugar to add", String(format: "%.0f g", grams),
                String(format: "Current must is about %.1f%%. Adding %.0f g raises it to %.1f%%.",
                       abvNow, grams, abvTarget))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Volume") {
                    HStack {
                        Text("Batch volume")
                        Spacer()
                        TextField("20", value: $volume, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("L")
                    }
                }

                Section("Sulfite") {
                    Picker("Calculator", selection: $sulfiteMode) {
                        Text("Free to molecular").tag(0)
                        Text("Target to free").tag(1)
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("pH")
                        Spacer()
                        TextField("3.5", value: $ph, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    if sulfiteMode == 0 {
                        HStack {
                            Text("Free SO2")
                            Spacer()
                            TextField("20", value: $freeSO2, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text("ppm")
                        }
                    } else {
                        HStack {
                            Text("Target molecular")
                            Spacer()
                            TextField("0.8", value: $targetMolecular, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text("ppm")
                        }
                    }

                    ResultBlock(result: sulfiteResult)
                }

                Section("Yeast nutrition") {
                    HStack {
                        Text("Target YAN")
                        Spacer()
                        TextField("200", value: $yanTarget, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("ppm")
                    }
                    HStack {
                        Text("Must YAN")
                        Spacer()
                        TextField("120", value: $yanCurrent, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("ppm")
                    }
                    ResultBlock(result: yanResult)
                }

                Section("Chaptalization") {
                    HStack {
                        Text("Current gravity")
                        Spacer()
                        TextField("1.060", value: $gravityNow, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Target ABV")
                        Spacer()
                        TextField("13", value: $abvTarget, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("%")
                    }
                    ResultBlock(result: chaptalResult)
                }
            }
            .navigationTitle("Doses")
        }
    }
}

private struct ResultBlock: View {
    let result: (title: String, value: String, detail: String)

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(result.title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(result.value)
                .font(.title3.weight(.semibold).monospacedDigit())
            Text(result.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
