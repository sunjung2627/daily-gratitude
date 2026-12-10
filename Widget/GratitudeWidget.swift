import SwiftUI
import WidgetKit
import AppIntents
struct Entry: TimelineEntry { let date: Date; let count: Int }
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now, count: 12) }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(Entry(date: .now, count: Store.count())) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date(); let next = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now))!
        completion(Timeline(entries: [Entry(date: now, count: Store.count(now)), Entry(date: next, count: Store.count(next))], policy: .after(next)))
    }
}
@main struct GratitudeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GratitudeWidget", provider: Provider()) { entry in
            Button(intent: AddGratitude()) {
                VStack(spacing: 2) {
                    Image(systemName: "heart.fill").font(.system(size: 20))
                    Text("\(entry.count)").font(.system(size: 18, weight: .semibold, design: .rounded)).minimumScaleFactor(0.4).lineLimit(1)
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            }.buttonStyle(.plain).accessibilityLabel("감사 \(entry.count)회, 한 번 추가").containerBackground(for: .widget) { Color.clear }
        }.configurationDisplayName("하루 감사").description("하트를 눌러 오늘의 감사를 기록하세요.").supportedFamilies([.accessoryCircular])
    }
}
