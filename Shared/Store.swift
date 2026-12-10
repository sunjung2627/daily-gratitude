import Foundation
import AppIntents
import WidgetKit

enum Store {
    static let group = "group.com.haphappy.gratitude"
    static func key(_ date: Date = .now) -> String {
        let f = DateFormatter(); f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"; return f.string(from: date)
    }
    static var defaults: UserDefaults { UserDefaults(suiteName: group)! }
    static var history: [String:Int] { defaults.dictionary(forKey: "history") as? [String:Int] ?? [:] }
    static var notes: [String:[String]] { defaults.dictionary(forKey: "notes") as? [String:[String]] ?? [:] }
    static func addNote(_ text: String) {
        var n = notes; n[key(), default: []].append(text); defaults.set(n, forKey: "notes"); change(1)
    }
    static func count(_ date: Date = .now) -> Int { history[key(date)] ?? 0 }
    static func change(_ delta: Int) {
        var h = history; let k = key(); h[k] = max(0, (h[k] ?? 0) + delta); defaults.set(h, forKey: "history"); WidgetCenter.shared.reloadAllTimelines()
    }
}
struct AddGratitude: AppIntent {
    static var title: LocalizedStringResource = "감사 추가"
    static var openAppWhenRun = false
    static var authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed
    func perform() async throws -> some IntentResult { Store.change(1); return .result() }
}
