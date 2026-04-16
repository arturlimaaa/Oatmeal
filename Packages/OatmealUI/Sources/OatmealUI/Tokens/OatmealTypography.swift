import SwiftUI

public enum OatmealTypography {
    // Note rendering
    public static let noteTitle = Font.system(size: 22, weight: .bold, design: .default)
    public static let noteHeading = Font.system(size: 17, weight: .semibold, design: .default)
    public static let noteSubheading = Font.system(size: 15, weight: .medium, design: .default)
    public static let noteBody = Font.system(size: 14, weight: .regular, design: .default)
    public static let noteCaption = Font.system(size: 12, weight: .regular, design: .default)

    // UI chrome
    public static let title = Font.system(size: 20, weight: .bold, design: .default)
    public static let headline = Font.system(size: 15, weight: .semibold, design: .default)
    public static let body = Font.system(size: 13, weight: .regular, design: .default)
    public static let caption = Font.system(size: 11, weight: .regular, design: .default)
    public static let badge = Font.system(size: 10, weight: .medium, design: .default)

    // Monospace for timestamps, durations
    public static let mono = Font.system(size: 12, weight: .regular, design: .monospaced)

    // Reading width constraint for note content
    public static let maxReadingWidth: CGFloat = 680

    // Line spacing
    public static let noteLineSpacing: CGFloat = 6
    public static let bodyLineSpacing: CGFloat = 4
}
