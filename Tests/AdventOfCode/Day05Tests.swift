import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day05Tests {
    let testData = "[9] [*9] [/2] [1->9] [oct] [bksp]"
    
    @Test func calculateTotal() async throws {
        let challenge = Day05(data: testData)
        #expect(0 == challenge.calculateTotal(for: []))
        #expect(1 == challenge.calculateTotal(for: [.number(9), .octal, .backspace]))
        #expect(2 == challenge.calculateTotal(for: [.number(9), .divide(2), .divide(2)]))
        #expect(4 == challenge.calculateTotal(for: [.number(9), .divide(2)]))
        #expect(5 == challenge.calculateTotal(for: [.number(9), .octal, .divide(2)]))
        #expect(8 == challenge.calculateTotal(for: [.number(9), .multiply(9), .backspace]))
        #expect(9 == challenge.calculateTotal(for: [.number(9)]))
        #expect(11 == challenge.calculateTotal(for: [.number(9), .octal]))
        #expect(13 == challenge.calculateTotal(for: [.number(9), .octal, .octal]))
        #expect(36 == challenge.calculateTotal(for: [.number(9), .divide(2), .multiply(9)]))
        #expect(40 == challenge.calculateTotal(for: [.number(9), .multiply(9), .divide(2)]))
        #expect(49 == challenge.calculateTotal(for: [.number(9), .number(9), .divide(2)]))
        #expect(81 == challenge.calculateTotal(for: [.number(9), .multiply(9)]))
        #expect(89 == challenge.calculateTotal(for: [.number(9), .multiply(9), .swap(1, 9)]))
        #expect(99 == challenge.calculateTotal(for: [.number(9), .number(9)]))
        #expect(119 == challenge.calculateTotal(for: [.number(9), .octal, .number(9)]))
        #expect(121 == challenge.calculateTotal(for: [.number(9), .multiply(9), .octal]))
        #expect(143 == challenge.calculateTotal(for: [.number(9), .number(9), .octal]))
        #expect(729 == challenge.calculateTotal(for: [.number(9), .multiply(9), .multiply(9)]))
        #expect(819 == challenge.calculateTotal(for: [.number(9), .multiply(9), .number(9)]))
        #expect(891 == challenge.calculateTotal(for: [.number(9), .number(9), .multiply(9)]))
        #expect(999 == challenge.calculateTotal(for: [.number(9), .number(9), .number(9)]))
    }
    
    @Test func testPart1() async throws {
        let challenge = Day05(data: testData)
        #expect(String(describing: challenge.part1()) == "4268")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day05(data: testData)
        #expect(String(describing: challenge.part2()) == "35332647")
    }
}
