import Foundation
import Algorithms
import RegexBuilder


struct Day07: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    struct Point: Equatable, Hashable {
        var x: Int
        var y: Int
    }
    
    enum Instruction: Hashable, Equatable {
        case at(Point)
        case from(dx: Int, dy: Int, from: String)
        case between(String, String)
    }
    
    func parseLine(line: String) -> (String, Instruction)? {
        let nameRef = Reference(Substring.self)
        let instructionRef = Reference(Instruction.self)
        
        let coordRegex = Regex {
            Capture {
                OneOrMore(.digit)
            }
            ","
            Capture {
                OneOrMore(.digit)
            }
        }
        let offsetRegex = Regex {
            Capture {
                ChoiceOf {
                    "+"
                    "-"
                }
                OneOrMore(.digit)
            }
            ","
            Capture {
                ChoiceOf {
                    "+"
                    "-"
                }
                OneOrMore(.digit)
            }
            " from "
            Capture {
                OneOrMore(.word)
            }
        }
        let betweenRegex = Regex {
            "between "
            Capture {
                OneOrMore(.word)
            }
            " and "
            Capture {
                OneOrMore(.word)
            }
        }
        
        let regex = Regex {
            Capture(as: nameRef) {
                OneOrMore(.word)
            }
            " is "
            TryCapture(as: instructionRef) {
                OneOrMore(.anyNonNewline)
            } transform: { text -> Instruction? in
                if let match = text.wholeMatch(of: Regex {
                    "at "
                    coordRegex
                }),
                   let x = Int(match.1),
                   let y = Int(match.2) {
                    return .at(Point(x: x, y: y))
                }
                
                if let match = text.wholeMatch(of: offsetRegex),
                   let dx = Int(match.1),
                   let dy = Int(match.2) {
                    return .from(
                        dx: dx,
                        dy: dy,
                        from: String(match.3)
                    )
                }
                
                if let match = text.wholeMatch(of: betweenRegex) {
                    return .between(String(match.1), String(match.2))
                }
                
                return nil
            }
        }
        
        if let match = line.wholeMatch(of: regex) {
            let name = String(match[nameRef])
            let instruction = match[instructionRef]
            return (name, instruction)
        }
        
        return nil
    }
    
    func parseInstructions() -> [String: Instruction] {
        var instructions: [String: Instruction] = [:]
        for line in data.components(separatedBy: .newlines) {
            if let (name, instruction) = parseLine(line: line) {
                instructions[name] = instruction
            }
        }
        
        return instructions
    }
    
    
    func resolveCoords(for target: String, instructions: [String: Instruction]) -> Point {
        guard let instruction = instructions[target] else {
            fatalError("Can't find target \(target)")
        }
        
        switch instruction {
        case .at(let point):
            return point
        case .from(let dx, let dy, let from):
            let basePoint = resolveCoords(for: from, instructions: instructions)
            return Point(x: basePoint.x + dx, y: basePoint.y + dy)
        case .between(let a, let b):
            let pointA = resolveCoords(for: a, instructions: instructions)
            let pointB = resolveCoords(for: b, instructions: instructions)
            return Point(x: (pointA.x + pointB.x) / 2, y: (pointA.y + pointB.y) / 2)
        }
    }
    
    func part1() -> String {
        let instructions = parseInstructions()
        let shovel = resolveCoords(for: "SHOVEL", instructions: instructions)
        return "\(shovel.x),\(shovel.y)"
    }
    
    func part2() -> String {
        let instructions = data.components(separatedBy: .newlines).lazy.compactMap(parseLine(line:))
        
        var nodeNames: Set<String> = []
        for (node, instruction) in instructions {
            nodeNames.insert(node)
            switch instruction {
            case .at: break
            case .from(_, _, let from):
                nodeNames.insert(from)
            case .between(let a, let b):
                nodeNames.insert(a)
                nodeNames.insert(b)
            }
        }
        
        let columnMapping = nodeNames.sorted().enumerated().reduce(into: [String: Int]()) { mapping, pair in
            let (index, name) = pair
            mapping[name] = index
        }
        
        var equations: [[Double]] = []
        var results: [[Double]] = []
        let nodeCount = nodeNames.count
        let emptyRow = [Double](repeating: 0, count: nodeCount)
        
        for (node, instruction) in instructions {
            switch instruction {
            case .at(let point):
                var row = emptyRow
                row[columnMapping[node]!] = 1
                equations.append(row)
                results.append([Double(point.x), Double(point.y)])
                
            case .from(let dx, let dy, let from):
                var row = emptyRow
                row[columnMapping[node]!] = 1
                row[columnMapping[from]!] = -1
                equations.append(row)
                results.append([Double(dx), Double(dy)])
                
            case .between(let a, let b):
                var row = emptyRow
                row[columnMapping[node]!] = 2
                row[columnMapping[a]!] = -1
                row[columnMapping[b]!] = -1
                equations.append(row)
                results.append([0, 0])
            }
        }
            
        while true {
            let pivotColumns = eliminate(equations: &equations, results: &results)
            let xColumn = columnMapping["X"]!
            
            if let row = pivotColumns.firstIndex(of: xColumn) {
                let dependencies = equations[row].indices.filter {
                    $0 != xColumn && abs(equations[row][$0]) > 1e-10
                }
                
                if dependencies.isEmpty {
                    return "\(Int(results[row][0])),\(Int(results[row][1]))"
                }
            } else {
                fatalError("No solution for X")
            }
        }
    }
    
    func eliminate(equations: inout [[Double]], results: inout [[Double]], tolerance: Double = 1e-10) -> [Int] {
        guard let columnCount = equations.first?.count else {
            return []
        }
        
        let rowCount = equations.count
        var pivotRow = 0
        var pivotColumns: [Int] = []
        
        for column in 0..<columnCount {
            guard pivotRow < rowCount else {
                break
            }
            
            var bestRow = pivotRow
            for row in pivotRow..<rowCount where abs(equations[row][column]) > abs(equations[bestRow][column]){
                bestRow = row
            }
            
            guard abs(equations[bestRow][column]) > tolerance else {
                continue
            }
            
            equations.swapAt(pivotRow, bestRow)
            results.swapAt(pivotRow, bestRow)
            
            let pivot = equations[pivotRow][column]
            for c in 0..<columnCount {
                equations[pivotRow][c] /= pivot
            }
            
            results[pivotRow][0] /= pivot
            results[pivotRow][1] /= pivot
            equations[pivotRow][column] = 1
            
            for row in 0..<rowCount where row != pivotRow {
                let factor = equations[row][column]
                
                guard factor != 0 else {
                    continue
                }
                
                for c in 0..<columnCount {
                    equations[row][c] -= factor * equations[pivotRow][c]
                }
                
                results[row][0] -= factor * results[pivotRow][0]
                results[row][1] -= factor * results[pivotRow][1]
                
                equations[row][column] = 0
            }
            
            pivotColumns.append(column)
            pivotRow += 1
        }
        
        return pivotColumns
    }
}
