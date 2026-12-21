import Foundation

enum BarItem: String, CaseIterable {
    case disk, memory, heat, battery

    static let key = "barItems"

    static func load() -> Set<BarItem> {
        guard let raw = UserDefaults.standard.stringArray(forKey: key) else { return [.disk] }
        return Set(raw.compactMap(BarItem.init))
    }

    static func save(_ items: Set<BarItem>) {
        UserDefaults.standard.set(allCases.filter(items.contains).map(\.rawValue), forKey: key)
    }
}

extension Model {
    var barText: String {
        BarItem.allCases.filter(barItems.contains).compactMap { item in
            switch item {
            case .disk: return freeLabel
            case .memory: return "\(L.t("barMemory")) \(memUsedPct) %"
            case .heat: return sensors.temperature.map { L.deg($0) }
            case .battery: return battery.map { "\(L.t("barBattery")) \($0.charge) %" }
            }
        }
        .joined(separator: " · ")
    }

    func setBarItem(_ item: BarItem, on: Bool) {
        if on { barItems.insert(item) } else { barItems.remove(item) }
        if !Demo.enabled { BarItem.save(barItems) }
        updateBarTimer()
    }
}
