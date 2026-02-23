import SwiftUI
import WidgetKit

/// Rectangular lock screen widget — shows Arabic text + optional meaning.
///
/// This is the largest lock screen widget (accessoryRectangular).
/// Shows:
/// - Arabic ayah text (truncated if too long)
/// - Surah reference
/// - Optional Turkish meaning (if config allows)
///
/// Size: ~160x55 points approximately
/// This is the MOST IMPORTANT widget for our use case.
///
/// Font Size Strategy:
/// - "small": Arabic 13pt, meaning 9pt
/// - "medium": Arabic 15pt, meaning 10pt (default)
/// - "large": Arabic 17pt, meaning 11pt
struct RectangularWidgetView: View {
    let entry: AyahTimelineEntry
    
    private var arabicFontSize: CGFloat {
        switch entry.config.fontSize {
        case "small": return 13
        case "large": return 17
        default: return 15
        }
    }
    
    private var meaningFontSize: CGFloat {
        switch entry.config.fontSize {
        case "small": return 9
        case "large": return 11
        default: return 10
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Surah reference (top line)
            HStack(spacing: 4) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
                
                Text(entry.ayah.reference)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                
                Spacer()
            }
            
            // Arabic text (main content)
            Text(entry.ayah.arabicText)
                .font(.system(size: arabicFontSize, weight: .regular))
                .environment(\.layoutDirection, .rightToLeft)
                .lineLimit(entry.config.arabicOnly ? 3 : 2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .trailing)
            
            // Turkish meaning (if enabled)
            if !entry.config.arabicOnly && !entry.ayah.meaningTR.isEmpty {
                Text(entry.ayah.meaningTR)
                    .font(.system(size: meaningFontSize))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 2)
    }
}

// MARK: - Preview

#if DEBUG
struct RectangularWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Arabic + Meaning
            RectangularWidgetView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig.defaultConfig
                )
            )
            .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
            .previewDisplayName("Arabic + Meaning")
            
            // Arabic Only
            RectangularWidgetView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig(arabicOnly: true, fontSize: "medium")
                )
            )
            .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
            .previewDisplayName("Arabic Only")
            
            // Large Font
            RectangularWidgetView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig(arabicOnly: false, fontSize: "large")
                )
            )
            .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
            .previewDisplayName("Large Font")
        }
    }
}
#endif
