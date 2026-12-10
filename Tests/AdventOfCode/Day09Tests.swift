import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day09Tests {
    // Smoke test data provided in the challenge question
    let testData = """
        ...#..
        ......
        F...F.
        L..7..
        ......
        ...#..
        """
    
    let testData2 = """
        ..........
        .|.F..|...
        ..|....-..
        ...L.F-..J
        L...#...-.
        .....-...|
        ..7#L..|..
        |.........
        ..||..-.-.
        ..........
        """
    
    @Test func testPart1() async throws {
        let challenge = Day09(data: testData)
        #expect(String(describing: challenge.part1()) == "290521")
        let challenge2 = Day09(data: testData2)
        #expect(String(describing: challenge2.part1()) == "1853455")
    }
    
    @Test func testPart2() async throws {
        let challenge = Day09(data: testData)
        #expect(String(describing: challenge.part2()) == "662985")
        let challenge2 = Day09(data: testData2)
        #expect(String(describing: challenge2.part2()) == "2663193")
    }
}
