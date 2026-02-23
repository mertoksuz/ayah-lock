import Foundation

/// Manages reading data from the App Group shared container.
///
/// Architecture:
/// The Flutter app writes ayah data to UserDefaults(suiteName: appGroupId).
/// This class reads that data for the WidgetKit extension.
///
/// CRITICAL: The App Group ID must match EXACTLY in:
/// 1. Runner.entitlements (main app)
/// 2. AyahLockWidgetExtension.entitlements (widget)
/// 3. AppGroupService.dart (Flutter side)
/// 4. This file (native side)
final class AppGroupStorage {
    
    static let shared = AppGroupStorage()
    
    // MARK: - Constants
    
    /// App Group identifier — MUST match Xcode entitlements & Flutter side
    private let appGroupId = "group.com.ayahlock.shared"
    
    /// UserDefaults keys (must match Flutter's AppGroupService)
    private let currentAyahKey = "current_ayah"
    private let ayahListKey = "ayah_list"
    private let widgetConfigKey = "widget_config"
    private let lastUpdateKey = "last_update"
    
    // Individual field keys (written by home_widget package)
    private let arabicKey = "ayah_arabic"
    private let meaningKey = "ayah_meaning_tr"
    private let surahNameKey = "surah_name"
    private let surahNumberKey = "surah_number"
    private let ayahNumberKey = "ayah_number"
    
    // MARK: - UserDefaults
    
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }
    
    // MARK: - Read Current Ayah
    
    /// Read the current ayah from App Group.
    /// Falls back to placeholder if no data available.
    func getCurrentAyah() -> AyahEntry {
        guard let defaults = userDefaults,
              let jsonString = defaults.string(forKey: currentAyahKey),
              let data = jsonString.data(using: .utf8) else {
            return readFromIndividualKeys() ?? AyahEntry.placeholder
        }
        
        do {
            let ayah = try JSONDecoder().decode(AyahEntry.self, from: data)
            return ayah
        } catch {
            return readFromIndividualKeys() ?? AyahEntry.placeholder
        }
    }
    
    /// Fallback: read from individual keys (written by home_widget).
    private func readFromIndividualKeys() -> AyahEntry? {
        guard let defaults = userDefaults,
              let arabic = defaults.string(forKey: arabicKey) else {
            return nil
        }
        
        return AyahEntry(
            id: 0,
            surahName: defaults.string(forKey: surahNameKey) ?? "—",
            surahNumber: defaults.integer(forKey: surahNumberKey),
            ayahNumber: defaults.integer(forKey: ayahNumberKey),
            arabicText: arabic,
            meaningTR: defaults.string(forKey: meaningKey) ?? ""
        )
    }
    
    // MARK: - Read Ayah Batch (for Timeline)
    
    /// Read pre-generated batch of ayahs for widget timeline.
    /// Flutter writes a JSON array of compact ayah strings.
    func getAyahBatch() -> [AyahEntry] {
        guard let defaults = userDefaults,
              let jsonString = defaults.string(forKey: ayahListKey),
              let data = jsonString.data(using: .utf8) else {
            return [getCurrentAyah()]
        }
        
        do {
            // The batch is stored as [String] where each string is a compact JSON
            let jsonArray = try JSONDecoder().decode([String].self, from: data)
            
            return jsonArray.compactMap { itemString -> AyahEntry? in
                guard let itemData = itemString.data(using: .utf8) else { return nil }
                return try? JSONDecoder().decode(AyahEntry.self, from: itemData)
            }
        } catch {
            return [getCurrentAyah()]
        }
    }
    
    // MARK: - Read Widget Config
    
    /// Read widget display configuration.
    func getWidgetConfig() -> WidgetConfig {
        guard let defaults = userDefaults,
              let jsonString = defaults.string(forKey: widgetConfigKey),
              let data = jsonString.data(using: .utf8) else {
            return WidgetConfig.defaultConfig
        }
        
        do {
            return try JSONDecoder().decode(WidgetConfig.self, from: data)
        } catch {
            return WidgetConfig.defaultConfig
        }
    }
    
    // MARK: - Last Update Time
    
    /// Get the timestamp of the last ayah update.
    func getLastUpdateTime() -> Date? {
        guard let defaults = userDefaults,
              let isoString = defaults.string(forKey: lastUpdateKey) else {
            return nil
        }
        
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: isoString)
    }
}
