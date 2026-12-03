import Testing

@testable import AdventOfCode


// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day03Tests {
    
    @Test func testPart1() async throws {
        #expect(Day03(data: """
            #...#
            .....
            .....
            .....
            #...#
            """).part1() == 1)
        #expect(Day03(data: """
            .#..#
            .....
            .....
            .#..#
            .....
            """).part1() == 1)
        #expect(Day03(data: """
            .....
            .....
            .##..
            .##..
            .....
            """).part1() == 1)
        #expect(Day03(data: """
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """).part1() == 1)
        #expect(Day03(data: """
            #..#
            .##.
            .##.
            #..#
            """).part1() == 2)
        #expect(Day03(data: """
            #...#
            .....
            ..#.#
            .....
            #.#.#
            """).part1() == 2)
        #expect(Day03(data: """
            #...#..
            .......
            ..#...#
            .......
            #...#..
            .......
            ..#...#
            """).part1() == 2)
        #expect(Day03(data: """
            .##..
            .##.#
            .....
            #.##.
            ..##.
            """).part1() == 2)
        #expect(Day03(data: """
            #.#.#
            .....
            #.#.#
            .....
            #.#.#
            """).part1() == 5)
        #expect(Day03(data: """
            #####
            #####
            #####
            #####
            #####
            """).part1() == 30)
    }
    
    @Test func testPart2() async throws {
        #expect(Day03(data: """
            #...#
            .....
            .....
            .....
            #...#
            """).part2() == 1)
        #expect(Day03(data: """
            .#...
            ....#
            .....
            #....
            ...#.
            """).part2() == 1)
        #expect(Day03(data: """
            ..#..
            .....
            #...#
            .....
            ..#..
            """).part2() == 1)
        #expect(Day03(data: """
            ....#..
            .......
            #......
            .......
            ......#
            .......
            ..#....
            """).part2() == 1)
        #expect(Day03(data: """
            #..#..#
            .......
            .......
            #..#..#
            .......
            .......
            #..#..#
            """).part2() == 6)
        #expect(Day03(data: """
            ..#....
            ....#..
            .#....#
            ...#...
            #....#.
            ..#....
            ....#..
            """).part2() == 6)
        #expect(Day03(data: """
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """).part2() == 5)
        #expect(Day03(data: """
            #######
            #######
            #######
            #######
            #######
            #######
            #######
            """).part2() == 196)
    }
}
