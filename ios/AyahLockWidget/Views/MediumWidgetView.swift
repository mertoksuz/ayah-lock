import SwiftUI
import WidgetKit

/// Medium (inline) lock screen widget — shows surah name and reference.
///
/// This appears as a single line on the lock screen (accessoryInline).
/// Format: "📖 البقرة 2:255"
///
/// Constraints:
/// - Single line only
/// - ~20 characters visible depending on device
/// - No custom fonts allowed in inline widgets
struct MediumWidgetView: View {
    let entry: AyahTimelineEntry
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "book.closed.fill")
            
            Text(entry.ayah.surahName)
                .fontWeight(.medium)
            
            Text("﴿\(entry.ayah.surahNumber):\(entry.ayah.ayahNumber)﴾")
                .foregroundStyle(.secondary)
        }
        .font(.system(size: 14))
    }
}

// MARK: - Preview

#if DEBUG
struct MediumWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        MediumWidgetView(
            entry: AyahTimelineEntry(
                date: Date(),
                ayah: AyahEntry.placeholder,
                config: WidgetConfig.defaultConfig
            )
        )
        .previewContext(WidgetPreviewContext(family: .accessoryInline))
    }
}
#endif
