import Foundation
import WidgetKit

enum Store {
    // The app owns the data. The widget no longer maintains a separate counter.
    static let group = "group.com.haphappy.gratitude"

    static func key(_ date: Date = .now) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    static var defaults: UserDefaults { .standard }
    static var history: [String:Int] {
        defaults.dictionary(forKey: "history") as? [String:Int] ?? [:]
    }
    static var notes: [String:[String]] {
        defaults.dictionary(forKey: "notes") as? [String:[String]] ?? [:]
    }

    // One-time best-effort migration from the previous App Group store.
    // If iOS allows access to the old suite, keep the user's existing records.
    static func migrateLegacyGroupDataIfNeeded() {
        let standard = UserDefaults.standard
        guard !standard.bool(forKey: "didMigrateLegacyGroupStore") else { return }
        if let legacy = UserDefaults(suiteName: group) {
            let oldHistory = legacy.dictionary(forKey: "history")
            let oldNotes = legacy.dictionary(forKey: "notes")
            if !standard.dictionary(forKey: "history").isPresent, let oldHistory {
                standard.set(oldHistory, forKey: "history")
            }
            if !standard.dictionary(forKey: "notes").isPresent, let oldNotes {
                standard.set(oldNotes, forKey: "notes")
            }
            if oldHistory != nil || oldNotes != nil ||
                standard.dictionary(forKey: "history") != nil ||
                standard.dictionary(forKey: "notes") != nil {
                standard.set(true, forKey: "didMigrateLegacyGroupStore")
            }
        }
    }

    static func addNote(_ text: String) {
        var n = notes
        n[key(), default: []].append(text)
        defaults.set(n, forKey: "notes")
        change(1)
    }

    static func count(_ date: Date = .now) -> Int { history[key(date)] ?? 0 }

    static func change(_ delta: Int) {
        var h = history
        let k = key()
        h[k] = max(0, (h[k] ?? 0) + delta)
        defaults.set(h, forKey: "history")
    }
}

private extension Optional where Wrapped == [String: Any] {
    var isPresent: Bool { self != nil }
}
