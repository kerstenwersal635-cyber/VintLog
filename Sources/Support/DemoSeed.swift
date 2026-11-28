import Foundation
import SwiftData

@MainActor
enum DemoSeed {
    static func seedIfNeeded(_ context: ModelContext) {
        guard LaunchOptions.seedDemoData else { return }

        let existing = (try? context.fetch(FetchDescriptor<Batch>()))?.count ?? 0
        guard existing == 0 else { return }

        let calendar = Calendar.current
        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: .now) ?? .now
        }

        let cabernet = Batch(
            name: "Cabernet 2026",
            fruit: "Cabernet Sauvignon",
            style: .red,
            stage: .primary,
            volumeLiters: 23,
            startedOn: day(-18),
            yeast: "EC-1118",
            targetABV: 13.5,
            notes: "Clone 8, 24 Brix at crush."
        )

        let chardonnay = Batch(
            name: "Chardonnay 2026",
            fruit: "Chardonnay",
            style: .white,
            stage: .secondary,
            volumeLiters: 18,
            startedOn: day(-34),
            yeast: "QA23",
            targetABV: 12.5,
            notes: "Barrel fermented, no malolactic."
        )

        let mead = Batch(
            name: "Wildflower Mead",
            fruit: "Wildflower honey",
            style: .mead,
            stage: .aging,
            volumeLiters: 11,
            startedOn: day(-96),
            yeast: "D47",
            targetABV: 12.0,
            notes: "Staggered nutrition at 24, 48 and 72 hours."
        )

        for batch in [cabernet, chardonnay, mead] {
            context.insert(batch)
        }

        let cabernetReadings: [(Int, Double, Double)] = [
            (-18, 1.092, 3.42),
            (-15, 1.070, 3.40),
            (-11, 1.040, 3.38),
            (-6, 1.014, 3.36),
            (-2, 0.998, 3.35)
        ]
        for (offset, sg, ph) in cabernetReadings {
            context.insert(Reading(batchID: cabernet.id, takenOn: day(offset), sg: sg, ph: ph, ta: 6.4, tempC: 24))
        }

        let chardonnayReadings: [(Int, Double, Double)] = [
            (-34, 1.088, 3.28),
            (-30, 1.062, 3.26),
            (-24, 1.030, 3.24),
            (-12, 1.002, 3.22)
        ]
        for (offset, sg, ph) in chardonnayReadings {
            context.insert(Reading(batchID: chardonnay.id, takenOn: day(offset), sg: sg, ph: ph, ta: 6.9, tempC: 19))
        }

        let additions: [(UUID, AdditionKind, Double, Int)] = [
            (cabernet.id, .sulfite, 3.0, -14),
            (cabernet.id, .nutrient, 12.0, -12),
            (chardonnay.id, .sulfite, 2.5, -30)
        ]
        for (batchID, kind, amount, offset) in additions {
            context.insert(Addition(batchID: batchID, date: day(offset), kind: kind, amount: amount, unit: "g"))
        }

        let tasks: [(UUID, String, Int)] = [
            (cabernet.id, "Rack off gross lees", 2),
            (cabernet.id, "Check free SO2", 9),
            (chardonnay.id, "Add bentonite", 4),
            (mead.id, "Second racking", 16)
        ]
        for (batchID, title, offset) in tasks {
            context.insert(Task(batchID: batchID, title: title, dueOn: day(offset)))
        }

        try? context.save()
    }
}
