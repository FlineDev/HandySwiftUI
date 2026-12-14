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
   func currentOperatingSystemPicksItsPlatform() {
      #if os(iOS)
         #expect(Platform.designTokenPlatform == .phone)
      #elseif os(tvOS)
         #expect(Platform.designTokenPlatform == .tv)
      #elseif os(visionOS)
         #expect(Platform.designTokenPlatform == .vision)
      #elseif os(watchOS)
         #expect(Platform.designTokenPlatform == .watch)
      #else
         #expect(Platform.designTokenPlatform == .mac)
      #endif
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
      #expect(Spacing.adjusted(1.3, for: .large) == 1.3)  // values off the 0.5 grid stay unchanged below the accessibility sizes
      #expect(Spacing.adjusted(1.1, for: .accessibility5) == 1)  // 1.375 would round up to 1.5, past the cap

      let accessibilityValues = DynamicTypeSize.allCases.filter(\.isAccessibilitySize).map { Spacing.adjusted(48, for: $0) }
      #expect(accessibilityValues == accessibilityValues.sorted())
      #expect(accessibilityValues.allSatisfy { $0 <= 48 * 1.25 })
   }

   @Test
   func cornerRadiusKeepsValueUpToXXXLargeAndScalesAtMost15Percent() {
      for size in DynamicTypeSize.allCases where !size.isAccessibilitySize {
         #expect(CornerRadius.adjusted(12, for: size) == 12, "\(size)")
      }
      #expect(CornerRadius.adjusted(12, for: .accessibility5) == 13.5)  // 13.8 would round up to 14, past the cap
      #expect(CornerRadius.adjusted(32, for: .accessibility5) == 36.5)  // 36.8 would round up to 37, past the cap
      #expect(CornerRadius.adjusted(20, for: .accessibility5) == 23)
      #expect(CornerRadius.adjusted(32, for: .accessibility1) == 33)  // 32.96 rounded to 0.5

      let accessibilityValues = DynamicTypeSize.allCases.filter(\.isAccessibilitySize).map { CornerRadius.adjusted(24, for: $0) }
      #expect(accessibilityValues == accessibilityValues.sorted())
      #expect(accessibilityValues.allSatisfy { $0 <= 24 * 1.15 })
      for value in [CGFloat(4), 6, 8, 10, 12, 14, 18, 20, 24, 28, 32] {
         #expect(CornerRadius.adjusted(value, for: .accessibility5) <= value * 1.15 + 0.001, "\(value)")
      }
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
   }

   @Test
   func fullOpacityStaysFullWithIncreasedContrast() {
      #expect(Opacity.adjusted(1, for: .increased) == 1)
   }

   @Test
   func fontSizesMapToTextStyles() {
      #if os(tvOS)
         let largestStyle = Font.TextStyle.title
      #else
         let largestStyle = Font.TextStyle.largeTitle
      #endif
      #expect(Font.Size.allCases.map(\.textStyle) == [.caption2, .caption, .subheadline, .body, .title3, .title, largestStyle])
   }

   @Test
   func sizedFontEqualsSystemTextStyleFontWithExplicitWeight() {
      #expect(Font.sized(.medium) == .system(.body, design: .default, weight: .regular))
      #expect(Font.sized(.large, weight: .semibold, design: .rounded) == .system(.title3, design: .rounded, weight: .semibold))
      #expect(Font.sized(.medium) != .body)
   }

   @Test
   func sizedTextKeepsTextConcatenation() {
      // Compiles only because `Text.font(_:weight:design:)` returns `Text`, not `some View`
      let combined: Text = Text(verbatim: "Total: ").font(.small) + Text(verbatim: "42").font(.small, weight: .bold)
      _ = combined
   }
}
