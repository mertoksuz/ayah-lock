import WidgetKit

/// Timeline provider for AyahLock widgets.
///
/// HOW WIDGET UPDATES WORK ON iOS:
/// ================================
///
/// iOS does NOT allow direct lock screen override. Instead:
///
/// 1. We use WidgetKit Lock Screen Widgets (iOS 16+).
/// 2. The widget displays an ayah from App Group UserDefaults.
/// 3. The Flutter app writes a new random ayah whenever:
///    a. User opens the app
///    b. User taps "New Ayah"
///    c. Background app refresh fires
/// 4. The widget refreshes based on our timeline policy.
///
/// TIMELINE REFRESH STRATEGY:
/// ==========================
///
/// We use `.after(date)` with 15-minute intervals.
/// Each timeline entry contains a different pre-generated ayah.
/// We generate 24 entries (covering ~6 hours of 15-min intervals).
///
/// When the phone locks:
/// - iOS doesn't directly notify the widget of lock events.
/// - However, the widget timeline advances, showing the next ayah.
/// - The Flutter app also writes a new ayah via App Group on lifecycle changes.
/// - We call WidgetCenter.shared.reloadAllTimelines() from Flutter.
///
/// PERFORMANCE CONSTRAINTS:
/// ========================
/// - Widget extension memory limit: ~30MB
/// - Widget render time budget: ~5 seconds
/// - Timeline entries should be pre-computed, not lazy
/// - Minimize JSON parsing in getTimeline
///
/// BEST REFRESH INTERVAL:
/// ======================
/// - 15 minutes is the minimum WidgetKit allows
/// - We generate 24 entries per timeline (6 hours coverage)
/// - After 6 hours, WidgetKit calls getTimeline again
/// - Budget-aware: iOS throttles widgets that refresh too often
///
struct AyahTimelineProvider: TimelineProvider {
    
    typealias Entry = AyahTimelineEntry
    
    private let storage = AppGroupStorage.shared
    
    // MARK: - Placeholder (while widget loads)
    
    func placeholder(in context: Context) -> AyahTimelineEntry {
        AyahTimelineEntry(
            date: Date(),
            ayah: AyahEntry.placeholder,
            config: WidgetConfig.defaultConfig
        )
    }
    
    // MARK: - Snapshot (for widget gallery preview)
    
    func getSnapshot(in context: Context, completion: @escaping (AyahTimelineEntry) -> Void) {
        let ayah = storage.getCurrentAyah()
        let config = storage.getWidgetConfig()
        
        let entry = AyahTimelineEntry(
            date: Date(),
            ayah: ayah,
            config: config
        )
        completion(entry)
    }
    
    // MARK: - Timeline Generation
    
    /// Generate a timeline of ayah entries.
    ///
    /// Strategy:
    /// 1. Read pre-generated ayah batch from App Group.
    /// 2. Create one entry per 15-minute interval.
    /// 3. Set refresh policy to `.after` the last entry's date.
    /// 4. WidgetKit will call getTimeline again after that date.
    ///
    /// If no batch is available, use the current single ayah
    /// and refresh after 30 minutes.
    func getTimeline(in context: Context, completion: @escaping (Timeline<AyahTimelineEntry>) -> Void) {
        let config = storage.getWidgetConfig()
        let batch = storage.getAyahBatch()
        
        var entries: [AyahTimelineEntry] = []
        let now = Date()
        
        if batch.count > 1 {
            // Use pre-generated batch — one entry per 15 minutes
            let interval: TimeInterval = 15 * 60 // 15 minutes
            
            for (index, ayah) in batch.enumerated() {
                let entryDate = now.addingTimeInterval(Double(index) * interval)
                entries.append(AyahTimelineEntry(
                    date: entryDate,
                    ayah: ayah,
                    config: config
                ))
            }
        } else {
            // Single ayah — create one entry, refresh soon
            let ayah = batch.first ?? storage.getCurrentAyah()
            entries.append(AyahTimelineEntry(
                date: now,
                ayah: ayah,
                config: config
            ))
        }
        
        // Refresh policy: reload after the last entry expires
        let refreshDate: Date
        if let lastEntry = entries.last {
            refreshDate = lastEntry.date.addingTimeInterval(15 * 60)
        } else {
            refreshDate = now.addingTimeInterval(30 * 60)
        }
        
        let timeline = Timeline(
            entries: entries,
            policy: .after(refreshDate)
        )
        
        completion(timeline)
    }
}

// MARK: - Timeline Entry

/// A single timeline entry containing an ayah to display.
struct AyahTimelineEntry: TimelineEntry {
    let date: Date
    let ayah: AyahEntry
    let config: WidgetConfig
}
