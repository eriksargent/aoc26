import Foundation
import Algorithms
import Utils


struct Day09: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    struct Point: Equatable, Hashable {
        var row: Int
        var col: Int
    }
    
    enum Direction: Equatable, Hashable {
        case up
        case down
        case left
        case right
        
        var opposite: Direction {
            switch self {
            case .up: return .down
            case .down: return .up
            case .left: return .right
            case .right: return .left
            }
        }
        
        func shiftIndexes(from row: Int, col: Int) -> (row: Int, col: Int) {
            switch self {
            case .up:
                return (row - 1, col)
            case .down:
                return (row + 1, col)
            case .left:
                return (row, col - 1)
            case .right:
                return (row, col + 1)
            }
        }
    }
    
    enum Entry: String, Equatable, Hashable {
        case obstruction = "#"
        case damaged = "."
        case vertical = "|"
        case horizontal = "-"
        case cornerBR = "F"
        case cornerBL = "7"
        case cornerTR = "L"
        case cornerTL = "J"
        
        func cost(atRow row: Int, column: Int) -> Int {
            let factor = (1 + row + column * 1000)
            let baseTime: Int = switch self {
            case .vertical: 2
            case .horizontal: 3
            case .cornerBR: 5
            case .cornerBL: 7
            case .cornerTR: 11
            case .cornerTL: 13
            default: 0
            }
            return factor * baseTime
        }
    }
    
    func isBlocked(at row: Int, col: Int, comingFrom direction: Direction, grid: [[Entry]]) -> Bool {
        guard row >= 0 && row < grid.count && col >= 0 && col < grid[row].count else {
            return true // Out of bounds is considered blocked
        }
        let entry = grid[row][col]
        
        if entry == .obstruction {
            return true
        }
        
        switch direction {
        case .up:
            return entry == .horizontal || entry == .cornerBL || entry == .cornerBR
        case .down:
            return entry == .horizontal || entry == .cornerTL || entry == .cornerTR
        case .left:
            return entry == .vertical || entry == .cornerTR || entry == .cornerBR
        case .right:
            return entry == .vertical || entry == .cornerTL || entry == .cornerBL
        }
    }
    
    func needsConnection(at row: Int, col: Int, comingFrom direction: Direction, grid: [[Entry]]) -> Bool {
        guard row >= 0 && row < grid.count && col >= 0 && col < grid[row].count else {
            return false // Out of bounds is considered blocked
        }
        let entry = grid[row][col]
        
        if entry == .obstruction {
            return false
        }
        
        switch direction {
        case .up:
            return entry == .vertical || entry == .cornerTL || entry == .cornerTR
        case .down:
            return entry == .vertical || entry == .cornerBL || entry == .cornerBR
        case .left:
            return entry == .horizontal || entry == .cornerTL || entry == .cornerBL
        case .right:
            return entry == .horizontal || entry == .cornerTR || entry == .cornerBR
        }
    }
    
    func solvePart1() -> (Int, [[Entry]]) {
        var grid = data.components(separatedBy: .newlines)
            .map({ line in line.compactMap({ Entry.init(rawValue: String($0)) }) })
            .filter({ !$0.isEmpty })
        
        var totalCost = 0
        var pass = 0
        while true {
            var addedThisPass = false
            for (rowIndex, row) in grid.enumerated() {
                for (colIndex, entry) in row.enumerated() {
                    if entry == .damaged {
                        let blockers = [Direction.up, .down, .left, .right].map { dir in
                            let (checkRow, checkCol) = dir.shiftIndexes(from: rowIndex, col: colIndex)
                            return isBlocked(at: checkRow, col: checkCol, comingFrom: dir.opposite, grid: grid)
                        }
                        
                        var newEntry: Entry?
                        switch (blockers[0], blockers[1], blockers[2], blockers[3]) {
                        case (true, true, false, false): newEntry = .horizontal
                        case (false, false, true, true): newEntry = .vertical
                        case (true, false, true, false): newEntry = .cornerBR
                        case (true, false, false, true): newEntry = .cornerBL
                        case (false, true, true, false): newEntry = .cornerTR
                        case (false, true, false, true): newEntry = .cornerTL
                        default: break
                        }
                        
                        if newEntry == nil {
                            let needsConnections = [Direction.up, .down, .left, .right].map { dir in
                                let (checkRow, checkCol) = dir.shiftIndexes(from: rowIndex, col: colIndex)
                                return needsConnection(at: checkRow, col: checkCol, comingFrom: dir.opposite, grid: grid)
                            }
                            switch (needsConnections[0], needsConnections[1], needsConnections[2], needsConnections[3]) {
                            case (true, true, false, false): newEntry = .vertical
                            case (false, false, true, true): newEntry = .horizontal
                            case (true, false, true, false): newEntry = .cornerTL
                            case (true, false, false, true): newEntry = .cornerTR
                            case (false, true, true, false): newEntry = .cornerBL
                            case (false, true, false, true): newEntry = .cornerBR
                            default: break
                            }
                        }
                        
                        if let newEntry {
                            grid[rowIndex][colIndex] = newEntry
                            totalCost += newEntry.cost(atRow: rowIndex, column: colIndex)
                            addedThisPass = true
                        }
                    }
                    else if pass == 0 && entry != .obstruction {
                        totalCost += entry.cost(atRow: rowIndex, column: colIndex)
                    }
                }
            }
            
//            print("Grid at the end of pass \(pass)")
//            for row in grid {
//                print(row.map({ $0.rawValue }).joined())
//            }
            
            if !addedThisPass {
                break
            }
            
            pass += 1
        }
        
        return (totalCost, grid)
    }
    
    func part1() -> Any {
        solvePart1().0
    }
    
    struct ShapeOptions: OptionSet {
        let rawValue: UInt8
        
        static let vertical   = Self(rawValue: 1 << 0)  // |
        static let horizontal = Self(rawValue: 1 << 1)  // -
        static let cornerBR   = Self(rawValue: 1 << 2)  // F
        static let cornerBL   = Self(rawValue: 1 << 3)  // 7
        static let cornerTR   = Self(rawValue: 1 << 4)  // L
        static let cornerTL   = Self(rawValue: 1 << 5)  // J
        
        static let all: Self = [
            .vertical, .horizontal, .cornerBR, .cornerBL, .cornerTR, .cornerTL
        ]
        
        static let opensUp: Self = [.vertical, .cornerTR, .cornerTL]
        static let opensDown: Self = [.vertical, .cornerBR, .cornerBL]
        static let opensLeft: Self = [.horizontal, .cornerBL, .cornerTL]
        static let opensRight: Self = [.horizontal, .cornerBR, .cornerTR]
        
        init(rawValue: UInt8) {
            self.rawValue = rawValue
        }
        
        init?(from entry: Entry) {
            switch entry {
            case .obstruction: return nil
            case .damaged: self = Self.all
            case .vertical: self = Self.vertical
            case .horizontal: self = Self.horizontal
            case .cornerBR: self = Self.cornerBR
            case .cornerBL: self = Self.cornerBL
            case .cornerTR: self = Self.cornerTR
            case .cornerTL: self = Self.cornerTL
            }
        }
    }
    
    func solvePart2(_ grid: [ShapeOptions?], width: Int, height: Int) -> [ShapeOptions?]? {
        struct Edge {
            let first: Int
            let second: Int
            let opensFromFirst: ShapeOptions
            let opensFromSecond: ShapeOptions
        }
        
        struct UnionFind {
            private var parents: [Int]
            private var sizes: [Int]
            
            init(count: Int) {
                parents = Array(0..<count)
                sizes = Array(repeating: 1, count: count)
            }
            
            mutating func root(of index: Int) -> Int {
                var index = index
                while parents[index] != index {
                    let parent = parents[index]
                    parents[index] = parents[parent]
                    index = parents[index]
                }
                return index
            }
            
            mutating func join(_ first: Int, _ second: Int) -> Bool {
                var firstRoot = root(of: first)
                var secondRoot = root(of: second)
                guard firstRoot != secondRoot else { return false }
                
                if sizes[firstRoot] < sizes[secondRoot] {
                    swap(&firstRoot, &secondRoot)
                }
                parents[secondRoot] = firstRoot
                sizes[firstRoot] += sizes[secondRoot]
                return true
            }
            
            mutating func size(of index: Int) -> Int {
                let root = root(of: index)
                return sizes[root]
            }
        }
        
        precondition(width > 0 && height > 0 && grid.count == width * height)
        let tiles = grid.indices.filter { grid[$0] != nil }
        guard !tiles.isEmpty else { return nil }
        
        var initial = grid
        var edges: [Edge] = []
        var outgoing = Array(repeating: [Edge](), count: grid.count)
        
        for index in tiles {
            let row = index / width
            let col = index % width
            let neighbors: [(index: Int?, here: ShapeOptions, there: ShapeOptions)] = [
                (row > 0 ? index - width : nil, .opensUp, .opensDown),
                (row < height - 1 ? index + width : nil, .opensDown, .opensUp),
                (col > 0 ? index - 1 : nil, .opensLeft, .opensRight),
                (col < width - 1 ? index + 1 : nil, .opensRight, .opensLeft),
            ]
            
            for neighbor in neighbors {
                guard let next = neighbor.index, grid[next] != nil else {
                    initial[index]?.subtract(neighbor.here)
                    continue
                }
                
                let edge = Edge(
                    first: index, second: next,
                    opensFromFirst: neighbor.here, opensFromSecond: neighbor.there
                )
                outgoing[index].append(edge)
                if index < next {
                    edges.append(edge)
                }
            }
        }
        
        func propagate(_ options: inout [ShapeOptions?], startingAt changed: [Int]) -> Bool {
            var pending: [Int] = []
            var queued = Array(repeating: false, count: options.count)
            
            func enqueue(_ index: Int) {
                guard !queued[index] else { return }
                queued[index] = true
                pending.append(index)
            }
            
            for index in changed { enqueue(index) }
            
            while let index = pending.popLast() {
                queued[index] = false
                guard let source = options[index], !source.isEmpty else { return false }
                
                for edge in outgoing[index] {
                    guard let original = options[edge.second] else { return false }
                    var remaining = original
                    let opening = source.intersection(edge.opensFromFirst)
                    
                    if opening.isEmpty {
                        remaining.subtract(edge.opensFromSecond)
                    } else if opening == source {
                        remaining.formIntersection(edge.opensFromSecond)
                    }
                    
                    guard !remaining.isEmpty else { return false }
                    if remaining != original {
                        options[edge.second] = remaining
                        enqueue(edge.second)
                    }
                }
            }
            
            return true
        }
        
        // Returns the tiles changed by loop pruning, or nil for a contradiction.
        func pruneLoops(_ options: inout [ShapeOptions?]) -> [Int]? {
            var forced = UnionFind(count: options.count)
            var possible = UnionFind(count: options.count)
            var possibleComponents = tiles.count
            var optionalEdges: [Edge] = []
            
            for edge in edges {
                guard let first = options[edge.first], let second = options[edge.second] else {
                    return nil
                }
                let firstOpening = first.intersection(edge.opensFromFirst)
                let secondOpening = second.intersection(edge.opensFromSecond)
                guard !firstOpening.isEmpty, !secondOpening.isEmpty else { continue }
                
                if possible.join(edge.first, edge.second) {
                    possibleComponents -= 1
                }
                
                // Propagation has made both endpoints agree on forced edges.
                if firstOpening == first {
                    if !forced.join(edge.first, edge.second),
                       forced.size(of: edge.first) < tiles.count {
                        return nil
                    }
                } else {
                    optionalEdges.append(edge)
                }
            }
            
            guard possibleComponents == 1 else { return nil }
            
            var changed: [Int] = []
            for edge in optionalEdges {
                let firstRoot = forced.root(of: edge.first)
                let secondRoot = forced.root(of: edge.second)
                guard firstRoot == secondRoot, forced.size(of: edge.first) < tiles.count else {
                    continue
                }
                
                // Opening this edge would close a loop before it covers every tile.
                guard let original = options[edge.first] else { return nil }
                let remaining = original.subtracting(edge.opensFromFirst)
                guard !remaining.isEmpty else { return nil }
                if remaining != original {
                    options[edge.first] = remaining
                    changed.append(edge.first)
                }
            }
            
            return changed
        }
        
        let shapes: [ShapeOptions] = [
            .vertical, .horizontal, .cornerBR, .cornerBL, .cornerTR, .cornerTL,
        ]
        
        func search(_ grid: [ShapeOptions?], startingAt changed: [Int]) -> [ShapeOptions?]? {
            var options = grid
            var pending = changed
            repeat {
                guard propagate(&options, startingAt: pending),
                      let pruned = pruneLoops(&options) else {
                    return nil
                }
                pending = pruned
            } while !pending.isEmpty
            
            var branchIndex: Int?
            var fewestChoices = Int.max
            for index in tiles {
                guard let candidates = options[index] else { return nil }
                let count = candidates.rawValue.nonzeroBitCount
                if count > 1 && count < fewestChoices {
                    branchIndex = index
                    fewestChoices = count
                    if count == 2 { break }
                }
            }
            
            guard let index = branchIndex, let candidates = options[index] else {
                return formsSingleLoop(options, width: width, height: height) ? options : nil
            }
            
            for shape in shapes where candidates.contains(shape) {
                var next = options
                next[index] = shape
                if let solved = search(next, startingAt: [index]) {
                    return solved
                }
            }
            
            return nil
        }
        
        return search(initial, startingAt: tiles)
    }
    
    func unflatten(_ options: [ShapeOptions?], width: Int) -> [[Entry]] {
        precondition(width > 0 && options.count.isMultiple(of: width))
        
        return stride(from: 0, to: options.count, by: width).map { start in
            options[start..<(start + width)].map { candidates -> Entry in
                guard let candidates else { return .obstruction }
                precondition(!candidates.isEmpty, "A usable tile has zero options")
                
                switch candidates {
                case .vertical:   return .vertical
                case .horizontal: return .horizontal
                case .cornerBR:   return .cornerBR
                case .cornerBL:   return .cornerBL
                case .cornerTR:   return .cornerTR
                case .cornerTL:   return .cornerTL
                default:          return .damaged
                }
            }
        }
    }
    
    func formsSingleLoop(_ grid: [ShapeOptions?], width: Int, height: Int) -> Bool {
        guard let start = grid.firstIndex(where: { $0 != nil }) else {
            return false
        }
        
        let pipeCount = grid.reduce(0) { count, tile in
            count + (tile == nil ? 0 : 1)
        }
        
        var visited: Set<Int> = [start]
        var stack = [start]
        
        while let index = stack.popLast() {
            guard let shape = grid[index], shape.rawValue.nonzeroBitCount == 1, ShapeOptions.all.contains(shape) else {
                return false
            }
            
            let row = index / width
            let col = index % width
            let edges: [(neighbor: Int?, here: ShapeOptions, there: ShapeOptions)] = [
                (row > 0 ? index - width : nil, .opensUp, .opensDown),
                (row < height - 1 ? index + width : nil, .opensDown, .opensUp),
                (col > 0 ? index - 1 : nil, .opensLeft, .opensRight),
                (col < width - 1 ? index + 1 : nil, .opensRight, .opensLeft),
            ]
            
            for edge in edges where edge.here.contains(shape) {
                guard let next = edge.neighbor,
                      let neighbor = grid[next],
                      !neighbor.intersection(edge.there).isEmpty else {
                    return false
                }
                
                if visited.insert(next).inserted {
                    stack.append(next)
                }
            }
        }
        
        return visited.count == pipeCount
    }
    
    func part2() -> Any {
        let grid = data.components(separatedBy: .newlines)
            .map({ line in line.compactMap({ Entry.init(rawValue: String($0)) }) })
            .filter({ !$0.isEmpty })
        
        let height = grid.count
        precondition(height > 0)
        let width = grid[0].count
        precondition(width > 0)
        
        let flatOptions = grid.flatMap { row in
            row.map { entry in
                ShapeOptions(from: entry)
            }
        }
        
        if let solution = solvePart2(flatOptions, width: width, height: height) {
            let unflattened = unflatten(solution, width: width)
//            for row in unflattened {
//                print(row.map(\.rawValue).joined())
//            }
            
            
            var totalCost = 0
            for (rowIndex, row) in unflattened.enumerated() {
                for (colIndex, entry) in row.enumerated() {
                    if entry != .obstruction {
                        totalCost += entry.cost(atRow: rowIndex, column: colIndex)
                    }
                }
            }
            return totalCost
        }
        
//        print(propagate(options: &flatOptions, width: width, height: height))
//        let unflattened = unflatten(flatOptions, width: width)
//        for row in unflattened {
//            print(row.map(\.rawValue).joined())
//        }
        
        return 0
    }
}
