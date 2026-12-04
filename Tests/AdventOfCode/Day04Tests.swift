import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day04Tests {
    // Smoke test data provided in the challenge question
    let testData = """
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """
    
    @Test func testPart1() async throws {
        let challenge = Day04(data: testData)
        #expect(challenge.part1() == 16)
    }
    
    @Test func testPart2() async throws {
        let challenge = Day04(data: """
            rro??
            ?g
            ?g???
            ??r?????
            ??g?
            ??
            yy?v?o
            ???v
            b?g??
            ?y??v?or
            ????r?o
            ??
            ?????
            ?r??v?r
            """)
        #expect(challenge.part2() == 16)
    }
}
