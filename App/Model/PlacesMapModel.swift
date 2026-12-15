import EntityRecognition
import Foundation
import VaultFormat

struct MapPlace: Sendable {
    let entity: KnownEntity
    let coordinate: PlaceCoordinate
}
struct PlacePin: Identifiable, Sendable {
    let entity: KnownEntity
    let coordinate: PlaceCoordinate
    let count: Int
    let intensity: Double
    /// The latest diary day that links the place; nil when none does.
    var lastDate: CalendarDate?
    var id: String { entity.file }
    var radius: Double {
        switch intensity {
        case ..<0.34: 12
        case ..<0.67: 17
        default: count == 0 ? 12 : 22
        }
    }
}
enum PlacesMapModel {
    static func pins(places: [MapPlace], usage: [EntityUsage]) -> [PlacePin] {
        let places = places.filter { $0.coordinate.isValid && $0.entity.kind == .place }
        let counts = Dictionary(uniqueKeysWithValues: usage.map { ($0.file, $0.totalCount) })
        let lastDates = Dictionary(uniqueKeysWithValues: usage.map { ($0.file, $0.lastDate) })
        let maximum = max(1, places.map { counts[$0.entity.file] ?? 0 }.max() ?? 0)
        return places.map {
            let count = max(0, counts[$0.entity.file] ?? 0)
            return PlacePin(
                entity: $0.entity, coordinate: $0.coordinate, count: count,
                intensity: Double(count) / Double(maximum), lastDate: lastDates[$0.entity.file] ?? nil)
        }.sorted { $0.id < $1.id }
    }

    /// The place the map opens on when the user's position is not known: the one visited last;
    /// on the same day the more visited, then the path. Nil when no place has a visit.
    static func mostRecent(_ pins: [PlacePin]) -> PlacePin? {
        pins.filter { $0.lastDate != nil }.max { a, b in
            if a.lastDate != b.lastDate { return a.lastDate! < b.lastDate! }
            if a.count != b.count { return a.count < b.count }
            return a.id > b.id
        }
    }

    /// Places the map cannot show yet, by name: the empty map offers them for editing.
    static func withoutCoordinates(entities: [KnownEntity], places: [MapPlace]) -> [KnownEntity] {
        let shown = Set(places.filter { $0.coordinate.isValid }.map(\.entity.file))
        return entities.filter { $0.kind == .place && !shown.contains($0.file) }.sorted {
            let order = $0.name.localizedStandardCompare($1.name)
            return order == .orderedSame ? $0.file < $1.file : order == .orderedAscending
        }
    }
}
