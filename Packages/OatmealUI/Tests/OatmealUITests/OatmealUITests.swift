import Testing
@testable import OatmealUI

@Suite("OatmealUI Design Tokens")
struct OatmealUITests {
    @Test("Spacing tokens have expected values")
    func spacingTokens() {
        #expect(OatmealSpacing.xxs == 2)
        #expect(OatmealSpacing.xs == 4)
        #expect(OatmealSpacing.sm == 8)
        #expect(OatmealSpacing.md == 12)
        #expect(OatmealSpacing.lg == 16)
        #expect(OatmealSpacing.xl == 24)
        #expect(OatmealSpacing.xxl == 32)
        #expect(OatmealSpacing.xxxl == 48)
    }

    @Test("Radii tokens have expected values")
    func radiiTokens() {
        #expect(OatmealRadii.sm == 4)
        #expect(OatmealRadii.md == 8)
        #expect(OatmealRadii.lg == 12)
        #expect(OatmealRadii.xl == 16)
        #expect(OatmealRadii.full == 999)
    }

    @Test("Typography max reading width is set")
    func typographyReadingWidth() {
        #expect(OatmealTypography.maxReadingWidth == 680)
    }

    @Test("Shadow styles are configured")
    func shadowStyles() {
        #expect(OatmealShadows.subtle.radius == 2)
        #expect(OatmealShadows.medium.radius == 8)
        #expect(OatmealShadows.elevated.radius == 16)
    }
}
