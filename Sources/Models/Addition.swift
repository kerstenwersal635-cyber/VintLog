import Foundation
import SwiftData

enum AdditionKind: String, CaseIterable, Identifiable, Codable {
    case yeast = "Yeast"
    case nutrient = "Nutrient"
    case sulfite = "Sulfite"
    case acid = "Acid"
    case tannin = "Tannin"
    case oak = "Oak"
    case enzyme = "Enzyme"
    case sugar = "Sugar"
    case fining = "Fining"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .yeast: return "circle.hexagongrid.fill"
        case .nutrient: return "leaf.fill"
        case .sulfite: return "aqi.medium"
        case .acid: return "drop.triangle.fill"
        case .tannin: return "cup.and.saucer.fill"
        case .oak: return "tree.fill"
        case .enzyme: return "waveform.path.ecg"
        case .sugar: return "cube.fill"
        case .fining: return "line.3.horizontal.decrease"
        }
    }
}

@Model
final class Addition {
    var batchID: UUID = UUID()
    var date: Date = Date()
    var kindRaw: String = AdditionKind.sulfite.rawValue
    var amount: Double = 0
    var unit: String = "g"
    var note: String = ""

    init(batchID: UUID, date: Date, kind: AdditionKind, amount: Double, unit: String, note: String = "") {
        self.batchID = batchID
        self.date = date
        self.kindRaw = kind.rawValue
        self.amount = amount
        self.unit = unit
        self.note = note
    }

    var kind: AdditionKind { AdditionKind(rawValue: kindRaw) ?? .sulfite }
    var amountText: String { "\(WineMath.trim(amount)) \(unit)" }
}
