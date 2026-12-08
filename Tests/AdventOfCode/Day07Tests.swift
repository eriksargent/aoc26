import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day07Tests {
    // Smoke test data provided in the challenge question
    let testData = """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    Y is +1,-1 from X
    Z is between Y and W
    Z is at 2,2
    W is at 0,0
    """
    
    @Test func testPart1() async throws {
        let challenge = Day07(data: testData)
        #expect(String(describing: challenge.part1()) == "10185,13797")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day07(data: testData)
        #expect(String(describing: challenge.part2()) == "3,5")
    }
}
