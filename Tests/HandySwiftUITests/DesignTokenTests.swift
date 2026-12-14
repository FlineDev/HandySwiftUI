import SwiftUI
import Testing

@testable import HandySwiftUI

struct DesignTokenTests {
   #if DEBUG
      @Test
      func spacingValuesPerPlatform() {
         let expected: [Platform: [CGFloat]] = [
            .phone: [4, 8, 12, 16, 24, 32, 48],
            .pad: [4, 8, 12, 16, 24, 32, 48],
            .mac: [4, 6, 10, 14, 20, 28, 40],
            .tv: [8, 16, 24, 32, 44, 56, 72],
            .vision: [6, 10, 14, 20, 28, 36, 52],
            .watch: [2, 4, 6, 8, 12, 16, 20],
         ]
         for (platform, values) in expected {
            let actual = [
               Spacing.xxSmall(for: platform), Spacing.xSmall(for: platform), Spacing.small(for: platform), Spacing.medium(for: platform),
               Spacing.large(for: platform), Spacing.xLarge(for: platform), Spacing.xxLarge(for: platform),
            ]
            #expect(actual == values, "\(platform)")
         }
      }

      @Test
      func cornerRadiusValuesPerPlatform() {
         let expected: [Platform: [CGFloat]] = [
            .phone: [4, 8, 12, 16, 24],
            .pad: [4, 8, 12, 16, 24],
            .mac: [4, 6, 10, 14, 20],
            .tv: [8, 12, 18, 24, 32],
            .vision: [6, 10, 14, 20, 28],
            .watch: [4, 6, 10, 14, 18],
         ]
         for (platform, values) in expected {
            let actual = [
               CornerRadius.xSmall(for: platform), CornerRadius.small(for: platform), CornerRadius.medium(for: platform),
               CornerRadius.large(for: platform), CornerRadius.xLarge(for: platform),
            ]
            #expect(actual == values, "\(platform)")
         }
      }
   #endif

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
