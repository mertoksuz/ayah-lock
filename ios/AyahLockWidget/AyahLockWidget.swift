import WidgetKit
import SwiftUI

/// Main WidgetKit widget definition for AyahLock.
///
/// Supports three lock screen widget families:
/// - accessoryCircular: Small circular widget (surah reference only)
/// - accessoryInline: Inline text widget (surah name + reference)
/// - accessoryRectangular: Rectangular widget (Arabic text + meaning)
///
/// Also supports home screen widgets:
/// - systemSmall: Compact ayah card
/// - systemMedium: Full ayah card with meaning
struct AyahLockWidget: Widget {
    let kind: String = "AyahLockWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: AyahTimelineProvider()
        ) { entry in
            AyahWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("AyahLock")
        .description("Rastgele Kur'an Ayeti")
        .supportedFamilies([
            // Lock Screen widgets (iOS 16+)
            .accessoryCircular,
            .accessoryInline,
            .accessoryRectangular,
            // Home Screen widgets
            .systemSmall,
            .systemMedium,
        ])
    }
}

// MARK: - Entry View Router

/// Routes to the correct view based on widget family.
struct AyahWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: AyahTimelineEntry
    
    var body: some View {
        switch family {
        // Lock Screen widgets
        case .accessoryCircular:
            SmallWidgetView(entry: entry)
            
        case .accessoryInline:
            MediumWidgetView(entry: entry)
            
        case .accessoryRectangular:
            RectangularWidgetView(entry: entry)
            
        // Home Screen widgets
        case .systemSmall:
            SystemSmallWidgetView(entry: entry)
            
        case .systemMedium:
            SystemMediumWidgetView(entry: entry)
            
        default:
            RectangularWidgetView(entry: entry)
        }
    }
}

// MARK: - Home Screen Widget Views

/// Home screen small widget — shows Arabic text with Islamic green background.
struct SystemSmallWidgetView: View {
    let entry: AyahTimelineEntry
    
    var body: some View {
        ZStack {
            // Islamic green gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.06, green: 0.24, blue: 0.17),
                    Color(red: 0.04, green: 0.18, blue: 0.13),
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 6) {
                // Surah reference
                Text(entry.ayah.reference)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(red: 0.78, green: 0.66, blue: 0.32).opacity(0.8))
                
                Spacer()
                
                // Arabic text
                Text(entry.ayah.arabicText)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.9))
                    .environment(\.layoutDirection, .rightToLeft)
                    .multilineTextAlignment(.center)
                    .lineLimit(4)
                    .minimumScaleFactor(0.6)
                
                Spacer()
                
                // App name
                Text("AyahLock")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(Color(red: 0.78, green: 0.66, blue: 0.32).opacity(0.4))
                    .tracking(2)
            }
            .padding(12)
        }
    }
}

/// Home screen medium widget — shows Arabic text + Turkish meaning.
struct SystemMediumWidgetView: View {
    let entry: AyahTimelineEntry
    
    var body: some View {
        ZStack {
            // Islamic green gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.06, green: 0.24, blue: 0.17),
                    Color(red: 0.04, green: 0.18, blue: 0.13),
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            HStack(spacing: 16) {
                // Left: Arabic text
                VStack(alignment: .trailing, spacing: 4) {
                    Text(entry.ayah.reference)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color(red: 0.78, green: 0.66, blue: 0.32).opacity(0.8))
                    
                    Spacer()
                    
                    Text(entry.ayah.arabicText)
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                        .environment(\.layoutDirection, .rightToLeft)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(Color(red: 0.78, green: 0.66, blue: 0.32).opacity(0.3))
                    .frame(width: 0.5)
                    .padding(.vertical, 8)
                
                // Right: Turkish meaning
                VStack(alignment: .leading, spacing: 4) {
                    Spacer()
                    
                    Text(entry.ayah.meaningTR)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                    
                    Spacer()
                    
                    Text("AyahLock")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(Color(red: 0.78, green: 0.66, blue: 0.32).opacity(0.4))
                        .tracking(2)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(14)
        }
    }
}

// MARK: - Previews

#if DEBUG
struct AyahLockWidget_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AyahWidgetEntryView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig.defaultConfig
                )
            )
            .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
            .previewDisplayName("Lock Screen Rectangular")
            
            AyahWidgetEntryView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig.defaultConfig
                )
            )
            .previewContext(WidgetPreviewContext(family: .systemSmall))
            .previewDisplayName("Home Screen Small")
            
            AyahWidgetEntryView(
                entry: AyahTimelineEntry(
                    date: Date(),
                    ayah: AyahEntry.placeholder,
                    config: WidgetConfig.defaultConfig
                )
            )
            .previewContext(WidgetPreviewContext(family: .systemMedium))
            .previewDisplayName("Home Screen Medium")
        }
    }
}
#endif
