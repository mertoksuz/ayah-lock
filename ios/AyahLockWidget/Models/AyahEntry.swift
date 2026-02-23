import Foundation

/// Ayah entry model for the iOS Widget.
/// Stored in App Group UserDefaults as JSON.
struct AyahEntry: Codable, Identifiable {
    let id: Int
    let surahName: String        // "sn" in compact JSON
    let surahNumber: Int         // "s"
    let ayahNumber: Int          // "a"
    let arabicText: String       // "ar"
    let meaningTR: String        // "tr"
    
    var reference: String {
        "\(surahName) (\(surahNumber):\(ayahNumber))"
    }
    
    var shortReference: String {
        "\(surahNumber):\(ayahNumber)"
    }
    
    // MARK: - Decode from compact JSON (written by Flutter)
    
    enum CodingKeys: String, CodingKey {
        case id
        case surahName = "sn"
        case surahNumber = "s"
        case ayahNumber = "a"
        case arabicText = "ar"
        case meaningTR = "tr"
    }
    
    // MARK: - Fallback Entry
    
    static let placeholder = AyahEntry(
        id: 1,
        surahName: "الفاتحة",
        surahNumber: 1,
        ayahNumber: 1,
        arabicText: "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
        meaningTR: "Rahmân ve Rahîm olan Allah'ın adıyla."
    )
}

/// Widget configuration model.
struct WidgetConfig: Codable {
    let arabicOnly: Bool
    let fontSize: String  // "small", "medium", "large"
    
    enum CodingKeys: String, CodingKey {
        case arabicOnly = "arabic_only"
        case fontSize = "font_size"
    }
    
    static let defaultConfig = WidgetConfig(
        arabicOnly: false,
        fontSize: "medium"
    )
}
