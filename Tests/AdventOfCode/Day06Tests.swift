import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day06Tests {
    // Smoke test data provided in the challenge question
    let testData = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """
    
    @Test func testPart1() async throws {
        let challenge = Day06(data: testData)
        #expect(String(describing: challenge.part1()) == "6")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day06(data: testData)
        #expect(String(describing: challenge.part2(debugCoords: true)) == "12,22")
    }
    
    @Test func searchSpace() {
        var result = Day06(data: testData).searchSpace(distance: 2, from: (x: 5, y: 10))
        var target = [(x: 3, y: 10), (x: 4, y: 11), (x: 4,y:  9), (x: 5, y: 12), (x: 5,y:  8), (x: 6, y: 11), (x: 6,y:  9), (x: 7, y: 10)]
        #expect(result.map(\.x) == target.map(\.x))
        #expect(result.map(\.y) == target.map(\.y))
        
        
        result = Day06(data: testData).searchSpace(distance: 3, from: (x: 0, y: 0))
        target = [(x: -3, y: 0), (x: -2, y: 1), (x: -2, y: -1), (x: -1, y: 2), (x: -1, y: -2), (x: 0, y: 3), (x: 0, y: -3), (x: 1, y: 2), (x: 1, y:-2), (x: 2, y: 1), (x: 2, y: -1), (x: 3, y: 0)]
        #expect(result.map(\.x) == target.map(\.x))
        #expect(result.map(\.y) == target.map(\.y))
    }
}
