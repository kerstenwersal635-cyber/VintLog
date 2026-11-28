import Foundation

/// Winemaking arithmetic. Every formula here is the one a home winemaker
/// would use on paper; the constants are documented so they can be checked.
enum WineMath {

    // MARK: gravity and sugar

    /// Approximate specific gravity of a sugar solution at 20 C.
    /// Standard cubic fit used by most brewing spreadsheets.
    static func sg(fromBrix brix: Double) -> Double {
        1 + (brix / (258.6 - (brix / 258.2) * 227.1))
    }

    /// Invert of `sg(fromBrix:)` by bisection. Exact enough for display.
    static func brix(fromSG sg: Double) -> Double {
        guard sg > 1 else { return 0 }
        var low = 0.0
        var high = 40.0
        for _ in 0..<60 {
            let mid = (low + high) / 2
            if self.sg(fromBrix: mid) < sg { low = mid } else { high = mid }
        }
        return (low + high) / 2
    }

    /// Potential alcohol of a must, %v/v. 0.59 is the usual brix->ABV factor.
    static func potentialAlcohol(brix: Double) -> Double { brix * 0.59 }

    /// Alcohol of a finished wine from starting and finishing gravity.
    /// 131 is the common "gravity points" factor (1.000 = 1 point).
    static func alcohol(og: Double, fg: Double) -> Double {
        max(0, (og - fg) * 131)
    }

    /// Residual sugar, g/L, from finishing gravity (approximation).
    static func residualSugar(fg: Double) -> Double {
        max(0, (fg - 0.998) * 1000 * 2.6)
    }

    // MARK: chapitalization

    /// Sugar needed to lift a volume from current to target alcohol.
    /// 17 g of sugar per litre raises alcohol by about 1 %v/v.
    static func sugarToReach(targetABV: Double, currentABV: Double, liters: Double) -> Double {
        let delta = targetABV - currentABV
        guard delta > 0, liters > 0 else { return 0 }
        return delta * liters * 17
    }

    // MARK: sulfur dioxide

    /// Molecular SO2 (mg/L) that a given free SO2 produces at a given pH.
    /// Molecular SO2 is the part that actually protects the wine; it collapses
    /// by roughly a factor of ten for every unit of pH.
    static func molecularSO2(free: Double, ph: Double) -> Double {
        free / (1 + pow(10, ph - 1.81))
    }

    /// Free SO2 needed to hit a target molecular SO2 at a given pH.
    static func freeSO2(targetMolecular: Double, ph: Double) -> Double {
        targetMolecular * (1 + pow(10, ph - 1.81))
    }

    /// Potassium metabisulfite grams that add `ppm` free SO2 to `liters`.
    /// 1 g KMeta yields about 0.576 g SO2, hence the 576 divisor.
    static func kmetaGrams(ppm: Double, liters: Double) -> Double {
        guard ppm > 0, liters > 0 else { return 0 }
        return (ppm * liters) / 576
    }

    /// Free SO2 ppm produced by `grams` of KMeta in `liters`.
    static func ppmFromKmeta(grams: Double, liters: Double) -> Double {
        guard liters > 0 else { return 0 }
        return (grams * 576) / liters
    }

    // MARK: yeast nutrition

    /// YAN (yeast assimilable nitrogen) still needed, mg/L.
    /// Reds are usually run at 250 mg/L, whites at 200.
    static func yanShortfall(target: Double, current: Double) -> Double {
        max(0, target - current)
    }

    /// Diammonium phosphate grams to close a YAN gap. DAP is 21 % nitrogen.
    static func dapGrams(yanNeeded: Double, liters: Double) -> Double {
        guard yanNeeded > 0, liters > 0 else { return 0 }
        return (yanNeeded * liters) / 210
    }

    // MARK: display

    /// Trims trailing zeros so "12.0" prints as "12" and 3.46 as "3.46".
    static func trim(_ value: Double, places: Int = 2) -> String {
        let f = NumberFormatter()
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = places
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    static func sgText(_ sg: Double) -> String { String(format: "%.3f", sg) }

    // MARK: warnings

    enum Warning: String {
        case none = ""
        case highPH = "pH above 3.8 - microbial risk, consider acid adjustment"
        case lowPH = "pH below 3.0 - harsh, check your meter"
        case dry = "Looks dry - confirm with two readings 3 days apart"
        case sweet = "Residual sugar present - stabilize before bottling"
        case hot = "Alcohol above 15% - yeast may struggle"
    }

    static func warning(sg: Double, ph: Double) -> Warning {
        if ph > 3.8 { return .highPH }
        if ph < 3.0 { return .lowPH }
        if sg <= 0.996 { return .dry }
        if sg >= 1.010 { return .sweet }
        return .none
    }
}
