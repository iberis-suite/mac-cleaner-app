import Foundation

enum AutoTrash {
    static let key = "autoTrashGB"
    static let choices = [0, 5, 10, 20, 50]

    static let delay: TimeInterval = {
        if ProcessInfo.processInfo.environment["MAC_CLEANER_TRASH_DIR"] != nil,
           let s = ProcessInfo.processInfo.environment["MAC_CLEANER_AUTOTRASH_DELAY"].flatMap(Double.init) { return s }
        return 600
    }()

    static func exceeded(bytes: Int64?, limitGB: Int) -> Bool {
        guard limitGB > 0, let bytes else { return false }
        return bytes >= Int64(limitGB) * 1_073_741_824
    }
}

extension Model {
    func setAutoTrash(_ gb: Int) {
        autoTrashGB = gb
        trashOverSince = nil
        guard !Demo.enabled else { return }
        UserDefaults.standard.set(gb, forKey: AutoTrash.key)
        checkAutoTrash()
    }

    func checkAutoTrash() {
        guard !Demo.enabled, !trashMeasuring, !autoEmptying else { return }
        guard AutoTrash.exceeded(bytes: trashBytes, limitGB: autoTrashGB), let bytes = trashBytes else {
            trashOverSince = nil
            return
        }
        guard let since = trashOverSince else {
            trashOverSince = Date()
            AlertCenter.shared.notify(title: String(format: L.t("autoTrashSoonTitle"), L.human(bytes: bytes)),
                                      body: L.t("autoTrashSoonBody"))
            return
        }
        guard Date().timeIntervalSince(since) >= AutoTrash.delay, !busy, let cli = cliPath else { return }
        autoEmptying = true
        CLIRun.start(cli: cli, args: ["trash", "--yes"], extraEnv: trashEnv) { [weak self] _, status in
            guard let self else { return }
            self.autoEmptying = false
            self.trashOverSince = status == 0 ? nil : .distantFuture
            if status == 0 { self.trashBytes = nil }
            AlertCenter.shared.notify(
                title: L.t(status == 0 ? "autoTrashDone" : "autoTrashFailed"),
                body: status == 0 ? String(format: L.t("freedAmount"), L.human(bytes: bytes)) : L.t("autoTrashFailedBody"))
            self.refresh()
            self.measureTrash()
        }
    }

    var trashEnv: [String: String] {
        estimates["trash"].map { ["MAC_CLEANER_TRASH_KB": String(Int($0))] } ?? [:]
    }

    nonisolated static func trashCount() -> Int? {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: trashURL.path) else { return nil }
        return names.filter { $0 != ".DS_Store" }.count
    }
}
