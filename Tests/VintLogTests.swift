import XCTest
@testable import VintLog

final class VintLogTests: XCTestCase {

    func testBrixToGravityRoundTrip() {
        let sg = WineMath.sg(fromBrix: 24)
        XCTAssertEqual(sg, 1.101, accuracy: 0.005, "24 Brix should land near 1.100")
        let back = WineMath.brix(fromSG: sg)
        XCTAssertEqual(back, 24, accuracy: 0.3, "Brix conversion should invert")
    }

    func testAlcoholFromGravityDrop() {
        XCTAssertEqual(WineMath.alcohol(og: 1.090, fg: 0.995), 12.4, accuracy: 0.2)
    }

    func testPotentialAlcohol() {
        XCTAssertEqual(WineMath.potentialAlcohol(brix: 20), 11.8, accuracy: 0.01)
    }

    func testMolecularSulfite() {
        let molecular = WineMath.molecularSO2(free: 30, ph: 3.4)
        XCTAssertGreaterThan(molecular, 0.5)
        XCTAssertLessThan(molecular, 1.2)
    }

    func testFreeSO2ForMolecularTarget() {
        let free = WineMath.freeSO2(targetMolecular: 0.8, ph: 3.5)
        let back = WineMath.molecularSO2(free: free, ph: 3.5)
        XCTAssertEqual(back, 0.8, accuracy: 0.02)
    }

    func testKmetaGrams() {
        XCTAssertEqual(WineMath.kmetaGrams(ppm: 30, liters: 20), 1.04, accuracy: 0.05)
        XCTAssertEqual(WineMath.ppmFromKmeta(grams: 1.04, liters: 20), 30, accuracy: 0.5)
    }

    func testSugarToReach() {
        let grams = WineMath.sugarToReach(targetABV: 13, currentABV: 12, liters: 20)
        XCTAssertEqual(grams, 340, accuracy: 1, "1 % ABV in 20 L = 340 g")
    }

    func testYANShortfallAndDAP() {
        let gap = WineMath.yanShortfall(target: 200, current: 120)
        XCTAssertEqual(gap, 80, accuracy: 0.001)
        XCTAssertEqual(WineMath.dapGrams(yanNeeded: gap, liters: 20), 7.6, accuracy: 0.1)
    }

    func testResidualSugar() {
        XCTAssertEqual(WineMath.residualSugar(fg: 0.998), 0, accuracy: 1.5)
        XCTAssertGreaterThan(WineMath.residualSugar(fg: 1.010), 25)
    }

    func testWarnings() {
        XCTAssertEqual(WineMath.warning(sg: 1.090, ph: 3.9), .highPH)
        XCTAssertEqual(WineMath.warning(sg: 1.090, ph: 2.9), .lowPH)
        XCTAssertEqual(WineMath.warning(sg: 0.994, ph: 3.4), .dry)
        XCTAssertEqual(WineMath.warning(sg: 1.020, ph: 3.4), .sweet)
        XCTAssertEqual(WineMath.warning(sg: 1.000, ph: 3.4), .none)
    }

    func testZeroInputsAreSafe() {
        XCTAssertEqual(WineMath.dapGrams(yanNeeded: 0, liters: 20), 0)
        XCTAssertEqual(WineMath.kmetaGrams(ppm: 0, liters: 0), 0)
        XCTAssertEqual(WineMath.sugarToReach(targetABV: 12, currentABV: 13, liters: 20), 0)
    }
}
