import Foundation
import SwiftData

@Model
final class Reading {
    var batchID: UUID = UUID()
    var takenOn: Date = Date()
    var sg: Double = 1.090
    var ph: Double = 3.5
    var ta: Double = 6.5
    var tempC: Double = 20
    var note: String = ""

    init(batchID: UUID, takenOn: Date, sg: Double, ph: Double, ta: Double, tempC: Double, note: String = "") {
        self.batchID = batchID
        self.takenOn = takenOn
        self.sg = sg
        self.ph = ph
        self.ta = ta
        self.tempC = tempC
        self.note = note
    }

    var brix: Double { WineMath.brix(fromSG: sg) }
    var alcohol: Double { WineMath.potentialAlcohol(brix: brix) }
}
