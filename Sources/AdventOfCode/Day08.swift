import Foundation
import Algorithms
import RegexBuilder


struct Day08: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    struct Puzzle {
        var seed: String
        var start: Int
        var length: Int
        
        init?(from data: String) {
            let seedRef = Reference(Substring.self)
            let startRef = Reference(Int.self)
            let lengthRef = Reference(Int.self)
            let regex = Regex {
                "Seed: "
                Capture(as: seedRef) {
                    OneOrMore(.word)
                }
                "\nPassword start: "
                TryCapture(as: startRef) {
                    OneOrMore(.digit)
                } transform: { Int($0) }
                "\nPassword length: "
                TryCapture(as: lengthRef) {
                    OneOrMore(.digit)
                } transform: { Int($0) }
            }
            
            guard let match = data.firstMatch(of: regex) else { return nil }
            self.seed = String(match[seedRef])
            self.start = match[startRef]
            self.length = match[lengthRef]
        }
        
        func charAt(index: Int) -> Character {
            let seedLength = seed.count
            var position = index - 1
            
            while position >= seedLength {
                // Minimize appendStart_N = seedLength + N * (N - 1) / 2 to find the N that starts the range that would contain the index
                let discriminant = 8 * (position - seedLength) + 1
                let n = (1 + Int(Double(discriminant).squareRoot())) / 2
                let appendStart = seedLength + n * (n - 1) / 2
                let offsetInAppend = position - appendStart
                // Start at the end of the range because it's reversed (2N - 2) then subtract back the index to get the offset from the end of the range
                position = 2 * n - 2 - offsetInAppend
            }
            
            return seed[seed.index(seed.startIndex, offsetBy: position)]
        }
    }
    
    func part1() -> String {
        guard let puzzle = Puzzle(from: data) else { return "" }
                
        var password = puzzle.seed
        var N = 1
        while password.count < puzzle.start + puzzle.length {
            let startIndex = password.index(password.startIndex, offsetBy: N - 1)
            let endIndex = password.index(startIndex, offsetBy: N)
            let selection = password[startIndex..<endIndex]
            password += String(selection).reversed()
            N += 1
        }
        
        let startIndex = password.index(password.startIndex, offsetBy: puzzle.start - 1)
        let endIndex = password.index(startIndex, offsetBy: puzzle.length)
        
        return String(password[startIndex..<endIndex])
    }
    
    func part2() -> String {
        guard var puzzle = Puzzle(from: data) else { return "" }
        puzzle.start += 100_000_000_000_000
                
        return String((puzzle.start..<(puzzle.start + puzzle.length)).map { puzzle.charAt(index: $0) })
    }
}
