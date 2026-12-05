import Foundation
import Algorithms


struct Day05: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    enum Button: CustomStringConvertible, Equatable {
        case number(Int)
        case multiply(Int)
        case divide(Int)
        case swap(Int, Int)
        case octal
        case backspace
        
        var description: String {
            switch self {
            case .number(let value): "[\(value)]"
            case .multiply(let value): "[*\(value)]"
            case .divide(let value): "[/\(value)]"
            case .swap(let a, let b): "[\(a)->\(b)]"
            case .octal: "[oct]"
            case .backspace: "[bksp]"
            }
        }
    }
    
    func parseButtons(from string: String) -> [Button] {
        // [*9] [7] [0->2] [*6] [9] [oct] [bksp] [1->9] [/3]
        string.matches(of: /\[(.*?)\]/).compactMap { match in
            let content = match.output.1
            if content == "oct" {
                return .octal
            }
            else if content == "bksp" {
                return .backspace
            }
            else if content.starts(with: "*") {
                let valueString = String(content.dropFirst())
                guard let value = Int(valueString) else { return nil }
                return .multiply(value)
            }
            else if content.starts(with: "/") {
                let valueString = String(content.dropFirst())
                guard let value = Int(valueString) else { return nil }
                return .divide(value)
            }
            else if content.contains("->") {
                let parts = content.split(separator: "->")
                guard parts.count == 2,
                      let a = Int(parts[0]),
                      let b = Int(parts[1]) else { return nil }
                return .swap(a, b)
            }
            else {
                guard let value = Int(content) else { return nil }
                return .number(value)
            }
        }
    }
    
    func calculateButton(total: Int, button: Button) -> Int? {
        var newTotal: Int
        switch button {
        case .number(let value):
            newTotal = total * 10 + value
        case .multiply(let value):
            newTotal = total * value
        case .divide(let value):
            if value == 0 { return nil }
            newTotal = total / value
        case .swap(let a, let b):
            var string = String(total)
            string = string.replacingOccurrences(of: String(a), with: String(b))
            newTotal = Int(string) ?? 0
        case .octal:
            let octalString = String(total, radix: 8)
            newTotal = Int(octalString) ?? 0
        case .backspace:
            newTotal = total / 10
        }
        
        if newTotal < 10000 {
            return newTotal
        }
        
        return nil
    }
    
    func calculateTotal(for buttons: [Button]) -> Int {
        var total = 0
        for button in buttons {
            if let newTotal = calculateButton(total: total, button: button) {
                total = newTotal
            }
        }
        return total
    }
    
    func part1() -> Any {
        var possibleValues: Set<Int> = [0]
        let allOptions = parseButtons(from: data)
        
        for option in allOptions {
            possibleValues.insert(calculateTotal(for: [option]))
        }
        
        for options in Algorithms.product(allOptions, allOptions) {
            // Don't bother calculating out the options that will transform 0 into another 0
            if options.0 == .backspace || options.0 == .octal { continue }
            if case .divide = options.0 { continue }
            if case .multiply = options.0 { continue }
            if case .swap(let first, _) = options.0, first != 0 { continue }
            
            possibleValues.insert(calculateTotal(for: [options.0, options.1]))
            
            for thirdOption in allOptions {
                possibleValues.insert(calculateTotal(for: [options.0, options.1, thirdOption]))
            }
        }
        
        return possibleValues.reduce(0, +)
    }
    
    func part2() -> Any {
        var possibleValues: Set<Int> = [0]
        let allOptions = parseButtons(from: data)
        var operationQueue: [(Int, Button)] = []
        
        for option in allOptions {
            // Don't bother calculating out the options that will transform 0 into another 0
            if option == .backspace || option == .octal { continue }
            if case .divide = option { continue }
            if case .multiply = option { continue }
            if case .swap(let first, _) = option, first != 0 { continue }
            
            operationQueue.append((0, option))
        }
        
        while let (value, operation) = operationQueue.popFirst() {
            if let newValue = calculateButton(total: value, button: operation) {
                let (inserted, _) = possibleValues.insert(newValue)
                if inserted && newValue != value {
                    for option in allOptions {
                        operationQueue.append((newValue, option))
                    }
                }
            }
        }
        
        return possibleValues.reduce(0, +)
    }
}
