import SwiftUI
import Testing

@testable import HandySwiftUI

struct DesignTokenTests {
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

   @Test
   func currentPlatformStepsMatchTheirPlatformVariant() {
      let platform = Platform.designTokenPlatform
      #if os(macOS)
         #expect(platform == .mac)
      #endif
      #expect(Spacing.medium == Spacing.medium(for: platform))
      #expect(Spacing.xxLarge == Spacing.xxLarge(for: platform))
      #expect(CornerRadius.medium == CornerRadius.medium(for: platform))
   }

   @Test
   func spacingKeepsValueUpToXXXLargeAndScalesAtMost25Percent() {
      for size in DynamicTypeSize.allCases where !size.isAccessibilitySize {
         #expect(Spacing.adjusted(16, for: size) == 16, "\(size)")
      }
      #expect(Spacing.adjusted(16, for: .accessibility1) == 17)  // 16.8 rounded to 0.5
      #expect(Spacing.adjusted(16, for: .accessibility3) == 18.5)  // 18.4 rounded to 0.5
      #expect(Spacing.adjusted(16, for: .accessibility5) == 20)
      #expect(Spacing.adjusted(72, for: .accessibility5) == 90)

      let accessibilityValues = DynamicTypeSize.allCases.filter(\.isAccessibilitySize).map { Spacing.adjusted(48, for: $0) }
      #expect(accessibilityValues == accessibilityValues.sorted())
      #expect(accessibilityValues.allSatisfy { $0 <= 48 * 1.25 })
   }

   @Test
   func cornerRadiusKeepsValueUpToXXXLargeAndScalesAtMost15Percent() {
      for size in DynamicTypeSize.allCases where !size.isAccessibilitySize {
         #expect(CornerRadius.adjusted(12, for: size) == 12, "\(size)")
      }
      #expect(CornerRadius.adjusted(12, for: .accessibility5) == 14)  // 13.8 rounded to 0.5
      #expect(CornerRadius.adjusted(32, for: .accessibility5) == 37)  // 36.8 rounded to 0.5
      #expect(CornerRadius.adjusted(32, for: .accessibility1) == 33)  // 32.96 rounded to 0.5

      let accessibilityValues = DynamicTypeSize.allCases.filter(\.isAccessibilitySize).map { CornerRadius.adjusted(24, for: $0) }
      #expect(accessibilityValues == accessibilityValues.sorted())
      #expect(accessibilityValues.allSatisfy { $0 <= 24 * 1.15 })
   }

   @Test
   func opacityLevels() {
      #expect(
         [Opacity.xxLight, Opacity.xLight, Opacity.light, Opacity.medium, Opacity.strong, Opacity.xStrong, Opacity.xxStrong]
            == [0.05, 0.10, 0.18, 0.35, 0.60, 0.75, 0.90]
      )
   }

   @Test(arguments: [(0.05, 0.3825), (0.18, 0.467), (0.90, 0.935)])
   func opacityMoves35PercentCloserToOpaqueWithIncreasedContrast(value: Double, increased: Double) {
      #expect(Opacity.adjusted(value, for: .standard) == value)
      #expect(abs(Opacity.adjusted(value, for: .increased) - increased) < 1e-12)
      #expect(Opacity.adjusted(1, for: .increased) == 1)
   }

   @Test
   func fontSizesMapToTextStyles() {
      #expect(Font.Size.allCases.map(\.textStyle).count == 7)
      #expect(Font.Size.xxSmall.textStyle == .caption2)
      #expect(Font.Size.xSmall.textStyle == .caption)
      #expect(Font.Size.small.textStyle == .subheadline)
      #expect(Font.Size.medium.textStyle == .body)
      #expect(Font.Size.large.textStyle == .title3)
      #expect(Font.Size.xLarge.textStyle == .title)
      #if os(tvOS)
         #expect(Font.Size.xxLarge.textStyle == .title)
      #else
         #expect(Font.Size.xxLarge.textStyle == .largeTitle)
      #endif
   }

   @Test
   func sizedFontEqualsSystemTextStyleFontWithExplicitWeight() {
      #expect(Font.sized(.medium) == .system(.body, design: .default, weight: .regular))
      #expect(Font.sized(.large, weight: .semibold, design: .rounded) == .system(.title3, design: .rounded, weight: .semibold))
      #expect(Font.sized(.medium) != .body)
   }
}
