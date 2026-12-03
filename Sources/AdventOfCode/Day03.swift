import Foundation
import Algorithms


struct Day03: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    func part1() -> Int {
        let treePairs: [[(Int, Int)]] = data
            .components(separatedBy: .newlines)
            .compactMap { line -> [(Int, Int)]? in
                if line.isEmpty { return nil }
                return line
                    .map { $0 == "#" ? 1 : 0 }
                    .enumerated()
                    .compactMap { index, value in
                        value == 1 ? index : nil
                    }
                    .combinations(ofCount: 2)
                    .map { ($0[0], $0[1]) }
            }
        
        var count = 0
        let rowCount = treePairs.count
        for (rowIndex, row) in treePairs.enumerated() {
            for treePair in row {
                let space = treePair.1 - treePair.0
                if rowIndex + space < rowCount,
                   treePairs[rowIndex + space].contains(where: { $0 == treePair }) {
                    count += 1
                }
            }
        }
        
        return count
    }
    
    struct FoundPointKey: Hashable {
        let p0: Int
        let p1: Int
        let p2: Int
        let p3: Int
        
        init?(points: [(Int, Int)]) {
            let hashes = points.map { Self.pointHash(x: $0.0, y: $0.1) }
            guard Set(hashes).count == 4 else { return nil }
            let ordered = hashes.sorted()
            p0 = ordered[0]
            p1 = ordered[1]
            p2 = ordered[2]
            p3 = ordered[3]
        }
        
        static func pointHash(x: Int, y: Int) -> Int {
            return (x << 16) | y
        }
    }
    
    func part2() -> Int {
        let treeGrid = data
            .components(separatedBy: .newlines)
            .compactMap { line -> [Bool]? in
                if line.isEmpty { return nil }
                return line.map { $0 == "#" ? true : false }
            }
        
        guard !treeGrid.isEmpty else { return 0 }
        
        let treeIndexes: [(Int, Int)] = treeGrid
            .enumerated()
            .flatMap { rowIndex, row in
                row.enumerated()
                    .compactMap { colIndex, cell in
                        cell ? (rowIndex, colIndex) : nil
                    }
            }
        
        var count = 0
        let height = treeGrid.count
        let width = treeGrid[0].count
        var found = Set<FoundPointKey>()
        
        for (index, (row, col)) in treeIndexes.enumerated().dropLast() {
            guard row < height && col < width else { continue }
            
            for nextIndex in (index + 1)..<treeIndexes.count {
                let (nextRow, nextCol) = treeIndexes[nextIndex]
                let rowDiff = nextRow - row
                let colDiff = nextCol - col
                
                let p3x = nextCol + rowDiff
                let p3y = nextRow - colDiff
                let p4x = p3x - colDiff
                let p4y = p3y - rowDiff
                
                guard p3x >= 0 && p3y >= 0 && p3x < width && p3y < height &&
                        p4x >= 0 && p4y >= 0 && p4x < width && p4y < height else { continue }
                guard treeGrid[p3y][p3x] && treeGrid[p4y][p4x] else { continue }
                
                if let key = FoundPointKey(points: [(col, row), (nextCol, nextRow), (p3x, p3y), (p4x, p4y)]), !found.contains(key) {
                    found.insert(key)
                    count += 1
                }
            }
        }
        
        return count
    }
}
