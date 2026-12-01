import Foundation
import Algorithms


struct Day01: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    // Splits input data into its component parts and convert from string.
    var entities: [Int] {
        data.split(separator: "\n").compactMap { Int($0) }
    }
    
    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        entities
            .grouped { $0 }
            .sorted { $0.value.count > $1.value.count }
            .prefix(3)
            .compactMap { $0.value.first }
            .reduce(1, { $0 * $1 })
    }
    
    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Any {
        entities
            .grouped { $0 }
            .sorted { $0.value.count < $1.value.count }
            .prefix(3)
            .compactMap { $0.value.first }
            .reduce(1, { $0 * $1 })
    }
}
