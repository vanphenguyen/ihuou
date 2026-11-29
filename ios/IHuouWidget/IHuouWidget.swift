// Widget ngoài màn hình chính của iPhone (BR-08).
//
// Widget KHÔNG tự tính lịch. App Flutter tính sẵn rồi ghi một chuỗi JSON vào
// App Group dùng chung; widget chỉ đọc và vẽ. Nhờ vậy luật tính lịch chỉ nằm ở
// một chỗ (Dart), và widget vẽ rất nhanh.
//
// Phần ghi dữ liệu ở lib/services/widget_bridge.dart.
// Các bước thêm target này vào Xcode ở docs/IOS_WIDGET.md.

import SwiftUI
import WidgetKit

// MARK: - Dữ liệu

/// Khớp với WidgetPayload trong lib/services/widget_bridge.dart.
private struct Payload: Decodable {
    let date: String
    let lessons: [String]
    let nextTitle: String
    let nextTime: String
    let tomorrow: String
    let dayOff: Bool
}

/// Một tiết đã tách từ chuỗi "tiết|giờ|môn|phòng".
struct WidgetLesson: Identifiable {
    let id = UUID()
    let period: String
    let time: String
    let subject: String
    let room: String

    /// Giờ bắt đầu, bỏ phần giờ kết thúc cho gọn trên widget nhỏ.
    var startTime: String {
        time.split(separator: "-").first.map(String.init) ?? time
    }
}

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let dayLabel: String
    let lessons: [WidgetLesson]
    let nextTitle: String
    let nextTime: String
    let tomorrowCount: String
    let tomorrowFirst: String
    let dayOff: Bool
    let hasData: Bool

    /// Dùng khi chưa mở app lần nào, hoặc chưa cấu hình App Group.
    static func empty(_ date: Date = Date()) -> ScheduleEntry {
        ScheduleEntry(
            date: date,
            dayLabel: "",
            lessons: [],
            nextTitle: "",
            nextTime: "",
            tomorrowCount: "",
            tomorrowFirst: "",
            dayOff: false,
            hasData: false
        )
    }
}

// MARK: - Đọc dữ liệu từ App Group

private enum Store {
    /// Phải khớp WidgetBridge.appGroupId trong Dart và cấu hình trong Xcode.
    static let appGroup = "group.com.phenv.ihuou"

    /// home_widget thêm tiền tố này vào mọi khóa.
    static let key = "ihuou_widget_payload"

    static func read() -> ScheduleEntry {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let raw = defaults.string(forKey: key),
            let data = raw.data(using: .utf8),
            let payload = try? JSONDecoder().decode(Payload.self, from: data)
        else {
            return .empty()
        }

        let lessons: [WidgetLesson] = payload.lessons.compactMap { line in
            let f = line.split(separator: "|", omittingEmptySubsequences: false)
                .map(String.init)
            guard f.count >= 4 else { return nil }
            return WidgetLesson(period: f[0], time: f[1], subject: f[2], room: f[3])
        }

        // "số tiết|giờ|môn đầu"
        let tom = payload.tomorrow.split(separator: "|", omittingEmptySubsequences: false)
            .map(String.init)

        return ScheduleEntry(
            date: Date(),
            dayLabel: payload.date,
            lessons: lessons,
            nextTitle: payload.nextTitle,
            nextTime: payload.nextTime,
            tomorrowCount: tom.count > 0 ? tom[0] : "",
            tomorrowFirst: tom.count > 2 ? tom[2] : "",
            dayOff: payload.dayOff,
            hasData: true
        )
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry { .empty() }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(Store.read())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let entry = Store.read()
        // Vẽ lại mỗi 30 phút để "tiết tiếp theo" không bị cũ. App cũng gọi
        // reloadAllTimelines mỗi lần dữ liệu đổi.
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Chữ hiển thị

// Widget không dùng được file .arb của Flutter, nên chữ nằm trong
// Localizable.strings của chính target này (xem docs/IOS_WIDGET.md).
private func t(_ key: String) -> String {
    NSLocalizedString(key, bundle: .main, comment: "")
}

// MARK: - Giao diện

/// Widget nhỏ: tiết tiếp theo.
private struct SmallView: View {
    let entry: ScheduleEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(t("widget.next"))
                .font(.caption2)
                .foregroundStyle(.secondary)

            if entry.dayOff {
                Text(t("widget.dayOff")).font(.headline)
            } else if entry.nextTitle.isEmpty {
                Text(t("widget.noLesson"))
                    .font(.headline)
                    .foregroundStyle(.secondary)
                if !entry.tomorrowFirst.isEmpty {
                    Spacer(minLength: 0)
                    Text(t("widget.tomorrow"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(entry.tomorrowFirst).font(.footnote).bold()
                }
            } else {
                Text(entry.nextTime).font(.title3).bold()
                Text(entry.nextTitle)
                    .font(.footnote)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
    }
}

/// Widget vừa và lớn: danh sách tiết trong ngày.
private struct ListView: View {
    let entry: ScheduleEntry
    let maxRows: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(t("widget.today"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if !entry.lessons.isEmpty {
                    Text("\(entry.lessons.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if entry.dayOff {
                Text(t("widget.dayOff")).font(.headline)
                Spacer(minLength: 0)
            } else if entry.lessons.isEmpty {
                Text(t("widget.noLesson"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            } else {
                ForEach(entry.lessons.prefix(maxRows)) { lesson in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(lesson.startTime)
                            .font(.caption2)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 42, alignment: .leading)
                        Text(lesson.subject)
                            .font(.footnote)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        if !lesson.room.isEmpty {
                            Text(lesson.room)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                if entry.lessons.count > maxRows {
                    Text("+\(entry.lessons.count - maxRows)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
    }
}

struct IHuouWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ScheduleEntry

    var body: some View {
        Group {
            if !entry.hasData {
                // Chưa mở app lần nào: nói rõ phải làm gì, đừng để widget trống.
                VStack(alignment: .leading, spacing: 4) {
                    Text("iHuou").font(.caption).foregroundStyle(.secondary)
                    Text(t("widget.openApp")).font(.footnote)
                }
            } else {
                switch family {
                case .systemSmall:
                    SmallView(entry: entry)
                case .systemLarge:
                    ListView(entry: entry, maxRows: 9)
                default:
                    ListView(entry: entry, maxRows: 4)
                }
            }
        }
        .containerBackground(for: .widget) {
            // Nền kính mờ theo kiểu iOS, tự đổi theo chế độ sáng/tối.
            ContainerRelativeShape().fill(.background.secondary)
        }
    }
}

@main
struct IHuouWidget: Widget {
    let kind = "IHuouWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            IHuouWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("iHuou")
        .description(t("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
