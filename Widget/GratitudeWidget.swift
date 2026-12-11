import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
    let date: Date
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: .now))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date()
        let next = Calendar.current.date(byAdding: .hour, value: 6, to: now) ?? now.addingTimeInterval(21600)
        completion(Timeline(entries: [Entry(date: now)], policy: .after(next)))
    }
}

@main struct GratitudeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GratitudeWidget", provider: Provider()) { _ in
            VStack(spacing: 3) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 21))
                Text("감사 기록")
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .widgetURL(URL(string: "haphappy://add-gratitude"))
            .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("하루 감사")
        .description("하트를 누르면 앱에서 감사가 기록됩니다.")
        .supportedFamilies([.accessoryCircular])
    }
}
