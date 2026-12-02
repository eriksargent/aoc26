import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day02Tests {
    @Test func testPart1() async throws {
        #expect(Day02(data: "roygbv").part1() == 11)
        #expect(Day02(data: "vbgyor").part1() == 30)
        #expect(Day02(data: "vvvvvv").part1() == 35)
    }
    
    @Test func testPart2() async throws {
        #expect(Day02(data: "vrvbvg").part2() == 33)
        #expect(Day02(data: "groovyyoyo").part2() == 55)
        #expect(Day02(data: "roygbvroygbvroygbv").part2() == 103)
    }
}
