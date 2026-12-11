import SwiftUI
import UIKit
import Combine
@main struct GratitudeApp: App { var body: some Scene { WindowGroup { Home() } } }
struct Home: View {
 @Environment(\.scenePhase) var phase
 @AppStorage("hideNotes") var hidden = false
 @State var history = Store.history
 @State var notes = Store.notes
 @State var today = Store.key()
 @State var expanded = false
 @State var draft = ""
 @State var a5 = true
 @State var pdf: URL?
 let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
 let pink = Color(red: 0.82, green: 0.48, blue: 0.60)
 func refresh() { history = Store.history; notes = Store.notes; today = Store.key() }
 var body: some View {
 TabView {
 NavigationStack { ScrollView { VStack(spacing: 22) {
 Text("오늘 내가 발견한 감사")
 Text("\(history[today] ?? 0)").font(.system(size: 68, weight: .light, design: .rounded)).monospacedDigit()
 Button { Store.change(1); refresh() } label: { Image(systemName: "heart.fill").font(.system(size: 125)).foregroundStyle(pink).overlay { Text("+1").foregroundStyle(.white) }.padding() }.accessibilityLabel("감사 추가")
 Text("감사할 때마다 하트를 톡.").font(.subheadline)
 Text("누적 감사 \(history.values.reduce(0,+))회").font(.title2)
 VStack(alignment: .leading, spacing: 12) {
 HStack { Text("한 줄 감사일기").bold(); Spacer(); Button { hidden.toggle() } label: { Image(systemName: hidden ? "eye.slash" : "eye") }.accessibilityLabel("일기 표시 전환") }
 Text(hidden ? "감사일기가 숨겨져 있어요." : (notes[today]?.last ?? "오늘의 감사한 순간을 남겨보세요.")).lineLimit(1).font(.subheadline)
 Button(expanded ? "기록창 접기" : "+ 한 줄 기록하기") { expanded.toggle() }
 if expanded { TextField("무엇이 감사했나요?", text: $draft, axis: .vertical).textFieldStyle(.roundedBorder)
 Button("저장하기 +1") { Store.addNote(draft.trimmingCharacters(in: .whitespacesAndNewlines)); draft = ""; expanded = false; refresh() }.disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
 }.padding().background(.white, in: RoundedRectangle(cornerRadius: 16))
 Text("나의 하루는 감사로 채워지고 있습니다.").font(.footnote)
 }.padding(24).frame(maxWidth: .infinity) }.background(Color(red: 1, green: 0.95, blue: 0.97)).navigationTitle("하루 감사") }.tabItem { Label("오늘의 감사", systemImage: "heart") }
 NavigationStack { List { ForEach(history.keys.sorted(by: >), id: \.self) { day in Section("\(day) · \(history[day] ?? 0)회") { ForEach(Array((notes[day] ?? []).enumerated()), id: \.offset) { item in Text(item.element) } } } }.navigationTitle("감사 기록") }.tabItem { Label("감사일기", systemImage: "book") }
 NavigationStack { Form { Toggle("메인 화면 일기 숨기기", isOn: $hidden); Toggle("A5 인쇄 (끄면 A4)", isOn: $a5); Button("PDF 만들기") { pdf = makePDF() }; if let pdf { ShareLink(item: pdf) { Label("PDF 공유 및 인쇄", systemImage: "square.and.arrow.up") } } }.navigationTitle("설정") }.tabItem { Label("설정", systemImage: "gear") }
 }.tint(pink)
  .onAppear { Store.migrateLegacyGroupDataIfNeeded(); refresh() }
  .onOpenURL { url in
      if url.scheme == "haphappy", url.host == "add-gratitude" {
          Store.change(1)
          refresh()
      }
  }
  .onChange(of: phase) { _, _ in refresh() }
  .onReceive(timer) { _ in refresh() }
  .preferredColorScheme(.light)
 }
 func makePDF() -> URL? {
 let bounds = CGRect(x: 0, y: 0, width: a5 ? 420 : 595, height: a5 ? 595 : 842)
 let url = FileManager.default.temporaryDirectory.appendingPathComponent("Gratitude-\(UUID().uuidString).pdf")
 let renderer = UIGraphicsPDFRenderer(bounds: bounds)
 do { try renderer.writePDF(to: url) { ctx in
 var y: CGFloat = 0
 func page() { ctx.beginPage(); y = 36; ("하루 감사 · HAP HAPPY" as NSString).draw(at: CGPoint(x: 36, y: y), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 18)]); y += 40 }
 func line(_ text: String) { let attrs: [NSAttributedString.Key:Any] = [.font: UIFont.systemFont(ofSize: 12)]; let width = bounds.width - 72
 // Split long entries into manageable chunks so each can fit on a page.
 var rest = text[...]; while !rest.isEmpty { let chunk = String(rest.prefix(100)); rest = rest.dropFirst(chunk.count); let h = (chunk as NSString).boundingRect(with: CGSize(width: width, height: 10000), options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attrs, context: nil).height + 8; if y+h > bounds.height-36 { page() }; (chunk as NSString).draw(with: CGRect(x: 36,y: y,width: width,height: h), options: [.usesLineFragmentOrigin,.usesFontLeading], attributes: attrs, context: nil); y += h }
 }
 page(); line("누적 감사 \(history.values.reduce(0,+))회"); for day in history.keys.sorted() { line("\(day) · \(history[day] ?? 0)회"); for note in notes[day] ?? [] { line(note) } }
 }; return url } catch { return nil }
 }
}
