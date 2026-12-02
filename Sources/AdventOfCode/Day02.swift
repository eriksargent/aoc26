import Foundation
import Algorithms


struct Day02: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    func charMapping(_ char: Character) -> Int? {
        switch char {
        case "r": return 1
        case "o": return 2
        case "y": return 3
        case "g": return 4
        case "b": return 5
        case "v": return 6
        default: return nil
        }
    }
    
    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Int {
        // First try, works, but I think I can do better
//        let instructions = data.compactMap(charMapping)
//        var pos = 1
//        var distance = 0
//        for instruction in instructions {
//            let shift = instruction - pos
//            if shift > 0 {
//                distance += shift
//            }
//            else {
//                distance += 6 + shift
//            }
//            pos = instruction
//        }
//        
//        return distance
        
        // This has to loop through the data more times and is about 2x slower than the first loop
//        return ("r" + data)
//            .compactMap(charMapping)
//            .adjacentPairs()
//            .map {
//                let shift = $1 - $0
//                if shift > 0 { return shift }
//                return 6 + shift
//            }
//            .sum()
        
        // This loop doesn't rely on data from the previous iteration (it uses the current/next instruction for the pos rather than tracking what it's last value was).
        // And lets the compiler unroll the loop. It's about an order of magnitude faster.
        let instructions = ("r" + data).compactMap(charMapping)
        let count = instructions.count
        var index = 0
        var distance = 0
        while index < count - 1 {
            let pos = instructions[index]
            let instruction = instructions[index + 1]
            index += 1
            let shift = instruction - pos
            if shift > 0 {
                distance += shift
            } else {
                distance += 6 + shift
            }
        }
        return distance
    }
    
    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Int {
        var start = 1
        var totalDistance = 0
        var instructions = data.compactMap(charMapping).reduce(into: [Int: Int](), { groups, instruction in
            groups[instruction, default: 0] += 1
        })
        while !instructions.isEmpty {
            let options = instructions.map {
                let shift = $0.key - start
                var distance = shift
                if shift <= 0 {
                    distance = 6 + shift
                }
                return (key: $0.key, count: $0.value, distance: distance)
            }
            guard let next = options.sorted(by: { $0.distance > $1.distance }).first else { break }
            start = next.key
            totalDistance += next.distance + ((next.count - 1) * 6)
            instructions[next.key] = nil
        }
        
        return totalDistance
    }
}
