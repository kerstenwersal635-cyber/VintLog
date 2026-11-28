import Foundation

enum CSV {
    static let header = "batch,style,stage,started,volume_l,reading_date,sg,ph,ta,temp_c,note"

    static func escape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }

    static func rows(batches: [Batch], readings: [Reading]) -> [String] {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withFullDate]
        var out = [header]
        for batch in batches {
            let mine = readings.filter { $0.batchID == batch.id }.sorted { $0.takenOn < $1.takenOn }
            if mine.isEmpty {
                out.append([
                    escape(batch.name), escape(batch.style.rawValue), escape(batch.stage.rawValue),
                    iso.string(from: batch.startedOn), WineMath.trim(batch.volumeLiters, places: 1),
                    "", "", "", "", "", ""
                ].joined(separator: ","))
                continue
            }
            for reading in mine {
                out.append([
                    escape(batch.name), escape(batch.style.rawValue), escape(batch.stage.rawValue),
                    iso.string(from: batch.startedOn), WineMath.trim(batch.volumeLiters, places: 1),
                    iso.string(from: reading.takenOn),
                    WineMath.sgText(reading.sg), WineMath.trim(reading.ph), WineMath.trim(reading.ta),
                    WineMath.trim(reading.tempC, places: 1), escape(reading.note)
                ].joined(separator: ","))
            }
        }
        return out
    }

    static func write(batches: [Batch], readings: [Reading]) -> URL? {
        let text = rows(batches: batches, readings: readings).joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("VintLog.csv")
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
