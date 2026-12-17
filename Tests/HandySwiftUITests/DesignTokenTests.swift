import SwiftUI
import Testing

@testable import HandySwiftUI

struct DesignTokenTests {
   @Test
   func spacingValuesOfCurrentPlatform() {
      #if os(iOS)
         let expected: [CGFloat] = [4, 8, 12, 16, 24, 32, 48]
      #elseif os(tvOS)
         let expected: [CGFloat] = [8, 16, 24, 32, 44, 56, 72]
      #elseif os(visionOS)
         let expected: [CGFloat] = [6, 10, 14, 20, 28, 36, 52]
      #elseif os(watchOS)
         let expected: [CGFloat] = [2, 4, 6, 8, 12, 16, 20]
      #else
         let expected: [CGFloat] = [4, 6, 10, 14, 20, 28, 40]
      #endif
      #expect([Spacing.xxSmall, Spacing.xSmall, Spacing.small, Spacing.medium, Spacing.large, Spacing.xLarge, Spacing.xxLarge] == expected)
   }

   @Test
   func cornerRadiusValuesOfCurrentPlatform() {
      #if os(iOS)
         let expected: [CGFloat] = [4, 8, 12, 16, 24]
      #elseif os(tvOS)
         let expected: [CGFloat] = [8, 12, 18, 24, 32]
      #elseif os(visionOS)
         let expected: [CGFloat] = [6, 10, 14, 20, 28]
      #elseif os(watchOS)
         let expected: [CGFloat] = [4, 6, 10, 14, 18]
      #else
         let expected: [CGFloat] = [4, 6, 10, 14, 20]
      #endif
      #expect([CornerRadius.xSmall, CornerRadius.small, CornerRadius.medium, CornerRadius.large, CornerRadius.xLarge] == expected)
   }

   @Test
   func opacityLevels() {
      #expect(
         [Opacity.xxLight, Opacity.xLight, Opacity.light, Opacity.medium, Opacity.strong, Opacity.xStrong, Opacity.xxStrong]
            == [0.05, 0.10, 0.18, 0.35, 0.60, 0.75, 0.90]
      )
   }

   @Test(arguments: [(0.05, 0.105_737), (0.18, 0.276_347), (0.90, 0.924_021), (1.0, 1.0)])
   func opacityIsRaisedToThePowerOf075WithIncreasedContrast(value: Double, increased: Double) {
      #expect(Opacity.adjusted(value, for: .standard) == value)
      #expect(abs(Opacity.adjusted(value, for: .increased) - increased) < 1e-6)
   }

   @Test
   func sizedFontEqualsSystemTextStyleFontWithExplicitWeight() {
      #expect(Font.sized(.medium) == .system(.body, design: .default, weight: .regular))
   }

   @Test
   func sizedTextKeepsTextConcatenation() {
      // Compiles only because `Text.font(_:weight:design:)` returns `Text`, not `some View`
      let combined: Text = Text(verbatim: "Total: ").font(.small) + Text(verbatim: "42").font(.small, weight: .bold)
      _ = combined
   }
}
