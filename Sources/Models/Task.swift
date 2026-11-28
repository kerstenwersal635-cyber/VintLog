import Foundation
import SwiftData

@Model
final class Task {
    var batchID: UUID = UUID()
    var title: String = ""
    var dueOn: Date = Date()
    var isDone: Bool = false
    var note: String = ""

    init(batchID: UUID, title: String, dueOn: Date, isDone: Bool = false, note: String = "") {
        self.batchID = batchID
        self.title = title
        self.dueOn = dueOn
        self.isDone = isDone
        self.note = note
    }

    var isDue: Bool { !isDone && dueOn <= Date() }
    var daysUntil: Int { Calendar.current.dateComponents([.day], from: Date(), to: dueOn).day ?? 0 }
}
