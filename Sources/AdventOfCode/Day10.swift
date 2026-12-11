import Foundation
import Algorithms
import Collections


struct Day10: AdventDay {
    // Save your data in a corresponding text file in the `Data` directory.
    var data: String
    
    struct Point: Equatable, Hashable {
        var x: Int
        var y: Int
        
        func adjacentPoints() -> [Point] {
            return [
                Point(x: x - 1, y: y),
                Point(x: x + 1, y: y),
                Point(x: x, y: y - 1),
                Point(x: x, y: y + 1)
            ]
        }
        
        func distance(to: Point) -> Int {
            return abs(x - to.x) + abs(y - to.y)
        }
    }
    
    enum Position {
        case wall
        case empty
        case shelter
    }
    
    struct QueuedCheck: Hashable, Equatable, Comparable {
        var point: Point
        var distance: Int
        var path: Set<Point>
        
        static func < (lhs: QueuedCheck, rhs: QueuedCheck) -> Bool {
            return lhs.distance < rhs.distance
        }
    }
    
    func available(from robot: Point, visited: Set<Point>, grid: inout [[Position]]) -> [Point] {
        robot.adjacentPoints()
            .filter { point in
                guard !visited.contains(point) else { return false }
                guard point.y >= 0 && point.y < grid.count else { return false }
                guard point.x >= 0 && point.x < grid[point.y].count else { return false }
                guard grid[point.y][point.x] != .wall else { return false }
                return true
            }
    }
    
    func nearestShelter(from robot: Point, in grid: inout [[Position]], availableShelters: inout Set<Point>) -> Point {
        return availableShelters.min { a, b in
            robot.distance(to: a) < robot.distance(to: b)
        }!
    }
    
    func moves(for robot: Point, in grid: inout [[Position]], availableShelters: inout Set<Point>) -> Int {
        var queue = Heap<QueuedCheck>(
            available(from: robot, visited: [], grid: &grid)
                .map {
                    QueuedCheck(
                        point: $0,
                        distance: nearestShelter(from: $0, in: &grid, availableShelters: &availableShelters).distance(to: $0),
                        path: [robot]
                    )
                }
        )
        
        while let next = queue.popMin() {
            if availableShelters.contains(next.point) {
                availableShelters.remove(next.point)
                return next.path.count
            }
            
            let newVisited = next.path.union([next.point])
            let newChecks = available(from: next.point, visited: newVisited, grid: &grid)
                .map {
                    let newDistance = nearestShelter(from: $0, in: &grid, availableShelters: &availableShelters).distance(to: $0)
                    return QueuedCheck(point: $0, distance: newDistance, path: newVisited)
                }
            queue.insert(contentsOf: newChecks)
        }
        
        return 0
    }
    
    func buildGrids() -> ([[[Position]]], [[Point]], [Set<Point>]) {
        var grids: [[[Position]]] = []
        var grid: [[Position]] = []
        var robotsList: [[Point]] = []
        var robots: [Point] = []
        var sheltersList: [Set<Point>] = []
        var shelters: Set<Point> = []
        for line in data.components(separatedBy: .newlines) {
            if line.isEmpty && !grid.isEmpty {
                grids.append(grid)
                grid = []
                robotsList.append(robots)
                robots = []
                sheltersList.append(shelters)
                shelters = []
                continue
            }
            var row: [Position] = []
            for char in line {
                switch char {
                case "#": row.append(.wall)
                case ".": row.append(.empty)
                case "@":
                    row.append(.empty)
                    robots.append(Point(x: row.count - 1, y: grid.count))
                case "S":
                    row.append(.shelter)
                    shelters.insert(Point(x: row.count - 1, y: grid.count))
                default: row.append(.wall)
                }
            }
            grid.append(row)
        }
        if !grid.isEmpty {
            grids.append(grid)
            robotsList.append(robots)
            sheltersList.append(shelters)
        }
        
        return (grids, robotsList, sheltersList)
    }
    
    func part1() -> Int {
        let (grids, robotsList, sheltersList) = buildGrids()
        
        var fullTotal = 1
        for (var grid, (robots, var shelters)) in zip(grids, zip(robotsList, sheltersList)) {
            var runningTotal = 0
            for robot in robots {
                let moves = moves(for: robot, in: &grid, availableShelters: &shelters)
                runningTotal += moves
            }
            fullTotal *= runningTotal
        }
        
        return fullTotal
    }
    
    
    // MARK: - Part 2
    struct QueuedCheck2: Hashable, Equatable, Comparable {
        var points: [Point]
        var distance: Int
        var moves: Int
        
        static func < (lhs: QueuedCheck2, rhs: QueuedCheck2) -> Bool {
            return lhs.distance < rhs.distance
        }
    }
    
    func available2(from robots: [Point], grid: inout [[Position]]) -> [[Point]] {
        [(1, 0), (-1, 0), (0, 1), (0, -1)]
            .map { dx, dy in
                robots.map { robot in
                    let newPoint = Point(x: robot.x + dx, y: robot.y + dy)
                    guard newPoint.y >= 0 && newPoint.y < grid.count,
                          newPoint.x >= 0 && newPoint.x < grid[newPoint.y].count,
                          grid[newPoint.y][newPoint.x] != .wall else { return robot } // Robot is stuck on this space for now
                    return newPoint
                }
            }
            .filter { $0 != robots }
    }
    
    func nearestShelterDistances2(from robots: [Point], in grid: inout [[Position]], shelters: Set<Point>) -> Int {
        robots.map {robot in
            let closest = shelters.min { a, b in
                robot.distance(to: a) < robot.distance(to: b)
            }!
            return robot.distance(to: closest)
        }.max() ?? 0
    }
    
    func moves2(for robots: [Point], in grid: inout [[Position]], shelters: Set<Point>) -> Int {
        var queue = Heap<QueuedCheck2>(
            [QueuedCheck2(points: robots, distance: nearestShelterDistances2(from: robots, in: &grid, shelters: shelters), moves: 0)]
        )
        
        var bestMoves: [[Point]: Int] = [robots: 0]
        while let next = queue.popMin() {
            guard next.moves == bestMoves[next.points] else { continue }
            if next.points.allSatisfy({ shelters.contains($0) }) {
                return next.moves
            }
            
            for nextAvailable in available2(from: next.points, grid: &grid) {
                
                let nextMoves = next.moves + 1
                
                guard nextMoves < bestMoves[nextAvailable, default: .max] else {
                    continue
                }
                
                bestMoves[nextAvailable] = nextMoves
                
                queue.insert(QueuedCheck2(points: nextAvailable, distance: nearestShelterDistances2(from: nextAvailable, in: &grid, shelters: shelters) + nextMoves, moves: nextMoves))
            }
        }
        
        return 0
    }
    
    func part2() -> Int {
        let (grids, robotsList, sheltersList) = buildGrids()
        
        var fullTotal = 1
        for (var grid, (robots, shelters)) in zip(grids, zip(robotsList, sheltersList)) {
            var runningTotal = 0
            let moves = moves2(for: robots, in: &grid, shelters: shelters)
            runningTotal += moves
            fullTotal *= runningTotal
        }
        
        return fullTotal
    }
}
