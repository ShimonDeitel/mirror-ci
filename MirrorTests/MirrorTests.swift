import XCTest
@testable import Mirror

final class MirrorTests: XCTestCase {

    func testCatastrophizingDetection() {
        let cats = ReframeLibrary.detectCategories(in: "This is a total disaster, I can't handle it", maxCategories: 2)
        XCTAssertTrue(cats.contains(.catastrophizing))
    }

    func testMindReadingDetection() {
        let cats = ReframeLibrary.detectCategories(in: "They must think I'm an idiot", maxCategories: 2)
        XCTAssertTrue(cats.contains(.mindReading))
    }

    func testAllOrNothingDetection() {
        let cats = ReframeLibrary.detectCategories(in: "I always mess everything up, every time", maxCategories: 2)
        XCTAssertTrue(cats.contains(.allOrNothing))
    }

    func testFallbackWhenNoKeywordsMatch() {
        let cats = ReframeLibrary.detectCategories(in: "banana pancake morning walk", maxCategories: 2)
        XCTAssertEqual(cats.count, 2)
    }

    func testSessionHasBetween3And5Prompts() {
        let session = ReframeLibrary.buildSession(for: "I'm such a failure, everyone thinks I'm useless", isPro: false)
        XCTAssertGreaterThanOrEqual(session.prompts.count, 3)
        XCTAssertLessThanOrEqual(session.prompts.count, 5)
    }

    func testProUnlocksMoreCategories() {
        let free = ReframeLibrary.buildSession(for: "I always fail and they must think I'm stupid, it's a disaster and I should have known better", isPro: false)
        let pro = ReframeLibrary.buildSession(for: "I always fail and they must think I'm stupid, it's a disaster and I should have known better", isPro: true)
        XCTAssertLessThanOrEqual(free.categories.count, 2)
        XCTAssertLessThanOrEqual(pro.categories.count, 4)
        XCTAssertGreaterThanOrEqual(pro.categories.count, free.categories.count)
    }

    func testPromptsAreDeduped() {
        let session = ReframeLibrary.buildSession(for: "I always fail, everyone thinks I'm a failure, disaster", isPro: true)
        let unique = Set(session.prompts.map { $0.text })
        XCTAssertEqual(unique.count, session.prompts.count)
    }

    @MainActor
    func testProductID() {
        XCTAssertEqual(Store.productID, "mirror_pro_unlock")
    }

    func testReframeSessionEncodesCategories() {
        let session = ReframeSession(thought: "test thought", categories: [.catastrophizing, .labeling], prompts: [ReframePrompt(text: "q1")])
        XCTAssertEqual(session.categories, ["catastrophizing", "labeling"])
        XCTAssertEqual(session.promptTexts, ["q1"])
    }

    func testDeterministicSameInputSameFallback() {
        let a = ReframeLibrary.detectCategories(in: "banana pancake morning walk", maxCategories: 2)
        let b = ReframeLibrary.detectCategories(in: "banana pancake morning walk", maxCategories: 2)
        XCTAssertEqual(a, b)
    }
}
