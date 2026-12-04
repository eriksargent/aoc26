import Foundation
import Algorithms


struct Day04: AdventDay {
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
        case "?": return -1
        default: return nil
        }
    }
    
    func part1() -> Int {
        let lines = data
            .components(separatedBy: .newlines)
            .filter({ !$0.isEmpty })
            .map { line in
                line.compactMap(charMapping)
            }
        
        var count = 0
        
        for line in lines {
            let length = line.count
            for windowSize in 1...length {
                let windows = line.chunks(ofCount: windowSize)
                guard var checkWindow = windows.first else { break }
                
                var isMatch = true
                for nextWindow in windows.dropFirst() where isMatch {
                    for (index, (lhs, rhs)) in zip(checkWindow, nextWindow).enumerated() {
                        if lhs == rhs || rhs == -1 {
                            continue
                        }
                        
                        if lhs == -1 {
                            // This position's unknown will need to become the same as the next window's value to maintain a match.
                            checkWindow[index] = rhs
                            continue
                        }
                        
                        // Pattern doesn't work, break out
                        isMatch = false
                        break
                    }
                }
                
                if isMatch {
//                    print("Line \(line) has a matching pattern of size \(windowSize): \(checkWindow)")
                    count += windowSize
                    break
                }
            }
        }
        
        return count
    }
    
    func part2() -> Int {
        let line = data
            .components(separatedBy: .newlines)
            .flatMap { line in
                line.compactMap(charMapping)
            }
        
        var count = 0
        
        let length = line.count
        for windowSize in 1...length {
            let windows = line.chunks(ofCount: windowSize)
            guard var checkWindow = windows.first else { break }
            
            var isMatch = true
            for nextWindow in windows.dropFirst() where isMatch {
                for (index, (lhs, rhs)) in zip(checkWindow, nextWindow).enumerated() {
                    if lhs == rhs || rhs == -1 {
                        continue
                    }
                    
                    if lhs == -1 {
                        // This position's unknown will need to become the same as the next window's value to maintain a match.
                        checkWindow[index] = rhs
                        continue
                    }
                    
                    // Pattern doesn't work, break out
                    isMatch = false
                    break
                }
            }
            
            if isMatch {
//                print("Line \(line) has a matching pattern of size \(windowSize): \(checkWindow)")
                count += windowSize
                break
            }
        }
        
        return count
    }
}
