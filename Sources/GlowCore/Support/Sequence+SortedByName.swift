import Foundation

extension Sequence {
    /// Sorts as Finder does, so "Lamp 2" comes before "Lamp 10".
    func sorted(byName name: KeyPath<Element, String>) -> [Element] {
        sorted { $0[keyPath: name].localizedStandardCompare($1[keyPath: name]) == .orderedAscending }
    }
}
