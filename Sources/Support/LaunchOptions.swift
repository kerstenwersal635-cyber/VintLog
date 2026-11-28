import Foundation

enum LaunchOptions {
    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static func intValue(for key: String) -> Int? {
        guard let index = arguments.firstIndex(of: key), arguments.indices.contains(index + 1) else { return nil }
        return Int(arguments[index + 1])
    }

    static var startTab: Int { intValue(for: "-startTab") ?? 0 }

    static var openFirstBatch: Bool { arguments.contains("-openFirstBatch") }

    static var seedDemoData: Bool { arguments.contains("-seedDemo") }

    static var isScreenshotRun: Bool { seedDemoData || arguments.contains("-startTab") }
}
