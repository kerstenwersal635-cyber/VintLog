import Foundation
import SwiftData

enum WineStyle: String, CaseIterable, Identifiable, Codable {
    case red = "Red"
    case white = "White"
    case rose = "Rose"
    case sparkling = "Sparkling"
    case fruit = "Fruit wine"
    case mead = "Mead"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .red: return "drop.fill"
        case .white: return "sun.max.fill"
        case .rose: return "leaf.fill"
        case .sparkling: return "sparkles"
        case .fruit: return "apple.logo"
        case .mead: return "hexagon.fill"
        }
    }

    var defaultTargetABV: Double {
        switch self {
        case .red: return 13.5
        case .white: return 12.5
        case .rose: return 12.0
        case .sparkling: return 11.5
        case .fruit: return 10.0
        case .mead: return 12.0
        }
    }
}

enum BatchStage: String, CaseIterable, Identifiable, Codable {
    case primary = "Primary"
    case secondary = "Secondary"
    case aging = "Aging"
    case bottled = "Bottled"

    var id: String { rawValue }

    var order: Int {
        switch self {
        case .primary: return 0
        case .secondary: return 1
        case .aging: return 2
        case .bottled: return 3
        }
    }
}

@Model
final class Batch {
    var id: UUID = UUID()
    var name: String = ""
    var fruit: String = ""
    var styleRaw: String = WineStyle.red.rawValue
    var stageRaw: String = BatchStage.primary.rawValue
    var volumeLiters: Double = 23
    var startedOn: Date = Date()
    var yeast: String = ""
    var targetABV: Double = 13.5
    var notes: String = ""
    var createdAt: Date = Date()

    init(name: String, fruit: String, style: WineStyle, stage: BatchStage,
         volumeLiters: Double, startedOn: Date, yeast: String,
         targetABV: Double, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.fruit = fruit
        self.styleRaw = style.rawValue
        self.stageRaw = stage.rawValue
        self.volumeLiters = volumeLiters
        self.startedOn = startedOn
        self.yeast = yeast
        self.targetABV = targetABV
        self.notes = notes
        self.createdAt = Date()
    }

    var style: WineStyle { WineStyle(rawValue: styleRaw) ?? .red }
    var stage: BatchStage { BatchStage(rawValue: stageRaw) ?? .primary }
    var daysSinceStart: Int { Calendar.current.dateComponents([.day], from: startedOn, to: Date()).day ?? 0 }
    var stageText: String { "\(stage.rawValue) | day \(daysSinceStart)" }
}
