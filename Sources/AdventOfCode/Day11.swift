import Foundation
import Algorithms
import RegexBuilder


struct Day11: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    enum Instr: Hashable, Equatable, Sendable {
        case add(Int)
        case sub(Int)
        case addIfG(Int, Int)
        case addIfL(Int, Int)
        case subIfG(Int, Int)
        case subIfL(Int, Int)
        
        init?(line: String) {
//            acc = acc + 48 if acc < 460
//            acc = 1538 - acc
            
            let ifComps = line.components(separatedBy: " if ")
            
            guard ifComps.count > 0 else { return nil }
            
            if ifComps[0].contains("acc = acc + "), let addVal = Int(ifComps[0].trimmingPrefix("acc = acc + ")) {
                if ifComps.count > 1 {
                    if ifComps[1].contains("acc < "), let value = Int(ifComps[1].trimmingPrefix("acc < ")) {
                        self = .addIfL(addVal, value)
                    }
                    else if ifComps[1].contains("acc > "), let value = Int(ifComps[1].trimmingPrefix("acc > ")) {
                        self = .addIfG(addVal, value)
                    }
                    else {
                        return nil
                    }
                }
                else {
                    self = .add(addVal)
                }
            }
            else if ifComps[0].contains(" - acc"), let subVal = Int(ifComps[0].trimmingPrefix("acc = ").components(separatedBy: " - acc")[0]) {
                if ifComps.count > 1 {
                    if ifComps[1].contains("acc < "), let value = Int(ifComps[1].trimmingPrefix("acc < ")) {
                        self = .subIfL(subVal, value)
                    }
                    else if ifComps[1].contains("acc > "), let value = Int(ifComps[1].trimmingPrefix("acc > ")) {
                        self = .subIfG(subVal, value)
                    }
                    else {
                        return nil
                    }
                }
                else {
                    self = .sub(subVal)
                }
            }
            else {
                return nil
            }
        }
        
        func execute(acc: inout Int) {
            switch self {
            case .add(let value):
                acc += value
            case .sub(let value):
                acc = value - acc
            case .addIfG(let addValue, let compareValue):
                if acc > compareValue {
                    acc += addValue
                }
            case .addIfL(let addValue, let compareValue):
                if acc < compareValue {
                    acc += addValue
                }
            case .subIfG(let subValue, let compareValue):
                if acc > compareValue {
                    acc = subValue - acc
                }
            case .subIfL(let subValue, let compareValue):
                if acc < compareValue {
                    acc = subValue - acc
                }
            }
        }
    }
    
    
    func part1() -> Int {
        let instructions = data.components(separatedBy: .newlines).compactMap(Instr.init)
        var acc = 2026
        for instruction in instructions {
            instruction.execute(acc: &acc)
        }
        return acc
    }

    func part2() -> Int {
        let instructions = data.components(separatedBy: .newlines).compactMap(Instr.init).reversed()
        
        var candidates = [2026...2026]
        
        for (index, instruction) in instructions.enumerated() {
            var newCandidates = [ClosedRange<Int>]()
            
            for candidate in candidates {
                switch instruction {
                case .add(let value):
                    newCandidates.append(candidate - value)
                case .sub(let value):
                    newCandidates.append(value - candidate)
                case .addIfG(let addValue, let compareValue):
                    let new = candidate - addValue
                    if let range = new.greaterThan(compareValue) {
                        newCandidates.append(range)
                    }
                    if let range = candidate.lessThanOrEqual(compareValue) {
                        newCandidates.append(range)
                    }
                case .addIfL(let addValue, let compareValue):
                    let new = candidate - addValue
                    if let range = new.lessThan(compareValue) {
                        newCandidates.append(range)
                    }
                    if let range = candidate.greaterThanOrEqual(compareValue) {
                        newCandidates.append(range)
                    }
                case .subIfG(let subValue, let compareValue):
                    let new = subValue - candidate
                    if let range = new.greaterThan(compareValue) {
                        newCandidates.append(range)
                    }
                    if let range = candidate.lessThanOrEqual(compareValue) {
                        newCandidates.append(range)
                    }
                case .subIfL(let subValue, let compareValue):
                    let new = subValue - candidate
                    if let range = new.lessThan(compareValue) {
                        newCandidates.append(range)
                    }
                    if let range = candidate.greaterThanOrEqual(compareValue) {
                        newCandidates.append(range)
                    }
                }
            }
            
            candidates = mergeRanges(newCandidates)
            
            print("\(candidates.count) at the end of \(index)")
        }
        
        return candidates.reduce(0) { total, range in
            total + (range.upperBound - range.lowerBound + 1)
        }
    }
    
    func mergeRanges(_ ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
        let sorted = ranges.sorted {
            if $0.lowerBound == $1.lowerBound {
                return $0.upperBound < $1.upperBound
            }
            return $0.lowerBound < $1.lowerBound
        }
        
        guard var current = sorted.first else { return [] }
        
        var merged: [ClosedRange<Int>] = []
        
        for next in sorted.dropFirst() {
            let overlaps = next.lowerBound <= current.upperBound
            let isAdjacent = current.upperBound != Int.max && next.lowerBound == current.upperBound + 1
            
            if overlaps || isAdjacent {
                current = current.lowerBound...max(current.upperBound, next.upperBound)
            }
            else {
                merged.append(current)
                current = next
            }
        }
        
        merged.append(current)
        return merged
    }
}


extension ClosedRange where Bound == Int {
    static func - (_ range: ClosedRange<Bound>, _ value: Int) -> ClosedRange<Int> {
        return (range.lowerBound - value)...(range.upperBound - value)
    }
    
    static func - (_ value: Int, _ range: ClosedRange<Bound>) -> ClosedRange<Int> {
        return (value - range.upperBound)...(value - range.lowerBound)
    }
    
    static func + (_ range: ClosedRange<Bound>, _ value: Int) -> ClosedRange<Int> {
        return (range.lowerBound + value)...(range.upperBound + value)
    }
    
    func greaterThan(_ value: Int) -> ClosedRange<Int>? {
        guard self.upperBound > value else { return nil }
        return Swift.max(self.lowerBound, value + 1)...self.upperBound
    }
    
    func greaterThanOrEqual(_ value: Int) -> ClosedRange<Int>? {
        guard self.upperBound >= value else { return nil }
        return Swift.max(self.lowerBound, value)...self.upperBound
    }
    
    func lessThan(_ value: Int) -> ClosedRange<Int>? {
        guard self.lowerBound < value else { return nil }
        return self.lowerBound...Swift.min(self.upperBound, value - 1)
    }
    
    func lessThanOrEqual(_ value: Int) -> ClosedRange<Int>? {
        guard self.lowerBound <= value else { return nil }
        return self.lowerBound...Swift.min(self.upperBound, value)
    }
}
