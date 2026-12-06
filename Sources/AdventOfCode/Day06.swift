import Foundation
import RegexBuilder
import Algorithms


struct Day06: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    class Light: Identifiable, Equatable, Hashable, CustomStringConvertible {
        var id: Int
        var connectionIds: [Int]
        var connections: Set<Light> = []
        var coords: (x: Int, y: Int)?
        
        init(id: Int) {
            self.id = id
            connectionIds = []
        }
        
        init?(string: String) {
            let idRef = Reference(Int?.self)
            let connectionIdsRef = Reference([Int].self)
            let regex = Regex {
                Capture(as: idRef) {
                    OneOrMore(.digit)
                } transform: { match in
                    Int(match)
                }
                "-"
                Capture(as: connectionIdsRef) {
                    ZeroOrMore {
                        OneOrMore(.digit)
                        ","
                    }
                    OneOrMore(.digit)
                } transform: { match in
                    match.split(separator: ",").compactMap { Int($0) }
                }
            }
            
            guard let match = string.firstMatch(of: regex),
                  let id = match[idRef] else { return nil }
            
            self.id = id
            self.connectionIds = match[connectionIdsRef]
        }
        
        static func == (lhs: Light, rhs: Light) -> Bool {
            return lhs.id == rhs.id
        }
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
        
        var description: String { "\(id)" }
    }
    
    func parseGraph() -> [Int: Light] {
        let lines = data
            .components(separatedBy: .whitespacesAndNewlines)
        
        var lights: [Int: Light] = [:]
        
        for line in lines {
            guard let light = Light(string: line) else { continue }
            lights[light.id] = light
        }
        
        for light in lights.values {
            let connectionIds = light.connectionIds
            let connections = connectionIds.map { id in
                if let existing = lights[id] {
                    return existing
                }
                
                let new = Light(id: id)
                lights[id] = new
                return new
            }
            for connectingLight in connections {
                light.connections.insert(connectingLight)
                connectingLight.connections.insert(light)
            }
        }
        
        return lights
    }
    
    func findLine(from start: Light, to end: Light) -> [Light]? {
        var visited: Set<Light> = []
        var searchQueue: [(Light, [Light])] = [(start, [start])]
        while let (next, path) = searchQueue.popFirst() {
            if next == end {
                return path
            }
            
            for possibility in next.connections {
                if visited.contains(possibility) { continue }
                visited.insert(possibility)
                searchQueue.append((possibility, path + [possibility]))
            }
        }
        
        return nil
    }
    
    func getCenter(inGraph lights: [Int: Light]) -> Light? {
        var corners: Set<Light> = []
        for light in lights.values {
            if light.connections.count == 2 {
                corners.insert(light)
            }
        }
        
        guard corners.count == 4,
              let firstCorner = corners.first,
              var nextNode = firstCorner.connections.first else { return nil }
        var orderedCorners = [firstCorner]
        var edges: [[Light]] = []
        var nextEdge = [firstCorner, nextNode]
        
        var lastNode = firstCorner
        while orderedCorners.count < 4 {
            guard let node = nextNode.connections
                .sorted(by: { $0.connections.count < $1.connections.count })
                .first(where: { $0 != lastNode }) else { return nil }
            
            nextEdge.append(node)
            if node.connections.count == 2 {
                orderedCorners.append(node)
                edges.append(nextEdge)
                nextEdge = [node]
            }
            
            lastNode = nextNode
            nextNode = node
        }
        
//        print("corners: \(orderedCorners)")
//        print("edges: \(edges)")
        
        guard edges.count == 3 else { return nil }
        let edgeLength = edges[0].count
        let startMidpoint = edges[0][edgeLength / 2]
        let endMidpoint = edges[2][edgeLength / 2]
        
//        print("Find path from \(startMidpoint) to \(endMidpoint)")
        guard let path = findLine(from: startMidpoint, to: endMidpoint) else { return nil }
//        print("Found path: \(path)")
        let middle = path[path.count / 2]
//        print("Middle: \(middle)")
        return middle
    }
    
    func part1() -> Any {
        let lights = parseGraph()
        return getCenter(inGraph: lights)?.id ?? -1
    }
    
    func part2() -> Any {
        return part2(debugCoords: false)
    }
    
    func part2(debugCoords: Bool) -> Any {
        let lights = parseGraph()
        
        guard let light1 = lights[1],
              let light2 = lights[2],
              let light3 = lights[3] else { return -1 }
        
        let targetId: Int
        if debugCoords {
            light1.coords = (x: 11, y: 20)
            light2.coords = (x: 10, y: 22)
            light3.coords = (x: 12, y: 20)
            targetId = 7
        }
        else {
            light1.coords = (x: 47, y: 30)
            light2.coords = (x: 29, y: 59)
            light3.coords = (x: 56, y: 35)
            targetId = 2026
        }
        
        guard let targetLight = lights[targetId] else { return -1 }

        guard let targetTo1 = findLine(from: targetLight, to: light1),
              let targetTo2 = findLine(from: targetLight, to: light2),
              let targetTo3 = findLine(from: targetLight, to: light3) else { return -1 }
        
        let firstSearch = searchSpace(distance: targetTo1.count - 1, from: light1.coords!)
        let secondSearch = searchSpace(distance: targetTo2.count - 1, from: light2.coords!)
        let thirdSearch = searchSpace(distance: targetTo3.count - 1, from: light3.coords!)
        
        var possibilities = firstSearch.filter { point in
            secondSearch.contains(where: { $0.x == point.x && $0.y == point.y }) &&
            thirdSearch.contains(where: { $0.x == point.x && $0.y == point.y })
        }
        
        if possibilities.count == 1 {
            return possibilities.first.map { "\($0.x),\($0.y)"} ?? "unknown"
        }
        
        // This was enough for the test case, but for the real puzzle all three radii are along the same line for trilateration
        // But we can figure out the equations for the possible corner locations and reduce it down to exact coordinates by using the width of the square (the input grid is a perfect square)
        var corners = [(Light, Int, Int, Int)]()
        for light in lights.values {
            if light.connections.count == 2 {
                let distanceTo1 = (findLine(from: light, to: light1)?.count ?? Int.max) - 1
                let distanceTo2 = (findLine(from: light, to: light2)?.count ?? Int.max) - 1
                let distanceTo3 = (findLine(from: light, to: light3)?.count ?? Int.max) - 1
                corners.append((light, distanceTo1, distanceTo2, distanceTo3))
            }
        }
        
        var cornerEquations = [(Light, m: Int, b: Int)]()
        for corner in corners {
            let possibleCorner1 = searchSpace(distance: corner.1, from: light1.coords!)
            let possibleCorner2 = searchSpace(distance: corner.2, from: light2.coords!)
            let possibleCorner3 = searchSpace(distance: corner.3, from: light3.coords!)
            
            // Plotting all of these, all are straight lines with a slope of either -1 or +1
            let possibleCorner = possibleCorner1.filter { point in
                possibleCorner2.contains(where: { $0.x == point.x && $0.y == point.y }) &&
                possibleCorner3.contains(where: { $0.x == point.x && $0.y == point.y })
            }
            
            let xDiff = possibleCorner[1].x - possibleCorner[0].x
            let yDiff = possibleCorner[1].y - possibleCorner[0].y
            let slope = yDiff / xDiff
            let b = possibleCorner[0].y - slope * possibleCorner[0].x
            
//            print("Corner \(corner.0.id) has slope \(slope) and y-intercept \(b): y = \(slope)x + \(b)")
            
            cornerEquations.append((corner.0, slope, b))
        }
//        print(cornerEquations)
        
        let bottomLeft = cornerEquations
            .filter { $0.m == -1 }
            .sorted(by: { $0.b < $1.b })
            .first!
        let bottomRight = cornerEquations
            .filter { $0.m == 1 }
            .sorted(by: { $0.b < $1.b })
            .first!
        
        let squareWidth = Int(sqrt(Double(lights.count))) - 1
        // -x1 + b1 = x2 - b2
        // x2 = x1 + width
        // b1 - b2 = 2*x1 + width;
        
        let bottomX = (bottomLeft.b - bottomRight.b - squareWidth) / 2
        let leftY = bottomLeft.m * bottomX + bottomLeft.b
        
//        print("Bottom left corner is at (\(bottomX), \(leftY))")
        
        guard let lineToBottomLeft = findLine(from: targetLight, to: bottomLeft.0) else { return -1 }
        let bottomLeftSearch = searchSpace(distance: lineToBottomLeft.count - 1, from: (x: bottomX, y: leftY))
        possibilities = possibilities.filter { point in
            bottomLeftSearch.contains(where: { $0.x == point.x && $0.y == point.y })
        }
        
//        print(possibilities)
        
        return possibilities.first.map { "\($0.x),\($0.y)"} ?? "unknown"
    }
    
    func searchSpace(distance: Int, from coords: (x: Int, y: Int)) -> [(x: Int, y: Int)] {
        var results: [(x: Int, y: Int)] = []
        for x in (coords.x - distance)...(coords.x + distance) {
            let yDistance = distance - abs(x - coords.x)
            results.append((x: x, y: coords.y + yDistance))
            if yDistance != 0 {
                results.append((x: x, y: coords.y - yDistance))
            }
        }
        return results
    }
}
