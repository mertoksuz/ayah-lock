import SwiftUI
import WidgetKit

/// Small (circular) lock screen widget — shows surah reference only.
///
/// This is the smallest lock screen widget format.
/// Due to extreme space constraints, we only show:
/// - Surah number : Ayah number
/// - A small Islamic ornament
///
/// Size: ~50x50 points (accessoryCircular)
struct SmallWidgetView: View {
    let entry: AyahTimelineEntry
    
    var body: some View {
        ZStack {
            // Background circle with gradient
            AccessoryWidgetBackground()
            
            VStack(spacing: 1) {
                // Small Quran icon
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                
                // Surah:Ayah reference
                Text("\(entry.ayah.surahNumber):\(entry.ayah.ayahNumber)")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct SmallWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        SmallWidgetView(
            entry: AyahTimelineEntry(
                date: Date(),
                ayah: AyahEntry.placeholder,
                config: WidgetConfig.defaultConfig
            )
        )
        .previewContext(WidgetPreviewContext(family: .accessoryCircular))
    }
}
#endif
