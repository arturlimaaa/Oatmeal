import SwiftUI

public enum OatmealColors {
    // Semantic colors using native macOS system colors
    // These automatically adapt to light/dark mode
    public static let background = Color(nsColor: .windowBackgroundColor)
    public static let surface = Color(nsColor: .controlBackgroundColor)
    public static let surfaceElevated = Color(nsColor: .underPageBackgroundColor)

    public static let textPrimary = Color(nsColor: .labelColor)
    public static let textSecondary = Color(nsColor: .secondaryLabelColor)
    public static let textTertiary = Color(nsColor: .tertiaryLabelColor)

    public static let accent = Color.accentColor
    public static let accentSubtle = Color.accentColor.opacity(0.15)

    public static let success = Color.green
    public static let warning = Color.orange
    public static let error = Color.red

    public static let border = Color(nsColor: .separatorColor)
    public static let borderSubtle = Color(nsColor: .separatorColor).opacity(0.5)

    public static let recording = Color.red
}
