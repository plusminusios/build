import XCTest
import ChatInputTextNode

final class ZovgramLatinInputTests: XCTestCase {
    func testMapsUppercaseAndLowercaseRussianLettersAndLeavesOtherTextAlone() {
        XCTAssertEqual(zovgramLatinInput("Зз Вв привет!"), "Zz Vv привет!")
        XCTAssertEqual(zovgramLatinInput("Latin 123 🙂"), "Latin 123 🙂")
    }

    func testReplacementPreservesUTF16Length() {
        let input = "З🙂в"
        XCTAssertEqual((zovgramLatinInput(input) as NSString).length, (input as NSString).length)
    }
}
