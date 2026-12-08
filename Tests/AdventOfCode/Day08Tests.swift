import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day08Tests {
    // Smoke test data provided in the challenge question
    let testData = """
    Seed: abcde
    Password start: 60
    Password length: 8
    """
    
    @Test func testPart1() async throws {
        let challenge = Day08(data: testData)
        #expect(String(describing: challenge.part1()) == "dceacbed")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day08(data: testData)
        #expect(String(describing: challenge.part2()) == "edebcaac")
    }
}
