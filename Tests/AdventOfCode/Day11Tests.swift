import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day11Tests {
    // Smoke test data provided in the challenge question
    let testData = """
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359

    """
    
    @Test func testPart1() async throws {
        let challenge = Day11(data: testData)
        #expect(String(describing: challenge.part1()) == "3545")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day11(data: testData)
        #expect(String(describing: challenge.part2()) == "40")
    }
}
