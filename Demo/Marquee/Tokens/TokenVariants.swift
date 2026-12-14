import HandySwiftUI
import SwiftUI

/// Candidate formulas for adapting tokens to Increase Contrast and large text sizes, to compare them in screenshots.
///
/// The contrast variants apply their formula as if Increase Contrast were on, because the setting cannot be forced in the environment.
/// The text size variants follow the real text size of the app.
extension TokenTuning {
   static let variants: [TokenTuning] = Self.contrastVariants + Self.textSizeVariants

   static func variant(id: String) -> TokenTuning? {
      self.variants.first { $0.id == id }
   }

   static let contrastVariants: [TokenTuning] = [
      .contrast(id: "contrast-standard", title: "Standard contrast (reference)") { $0.value },
      .contrast(id: "contrast-current", title: "A: 35 % closer to 1.0 (current)") { $0.value + (1 - $0.value) * 0.35 },
      .contrast(id: "contrast-power", title: "B: power curve v^0.75") { pow($0.value, 0.75) },
      .contrast(id: "contrast-step", title: "C: one level up") { token in
         let levels = OpacityToken.allCases
         let index = levels.firstIndex(of: token)!
         return index + 1 < levels.count ? levels[index + 1].value : 1
      },
      .contrast(id: "contrast-mild", title: "D: faint tints unchanged, 20 % closer to 1.0 above") { token in
         token.value <= Opacity.xLight ? token.value : token.value + (1 - token.value) * 0.2
      },
   ]

   static let textSizeVariants: [TokenTuning] = [
      .textSize(id: "size-none", title: "A: no token scaling", spacingMax: 1, radiusMax: 1, firstGrowingSize: .accessibility1),
      TokenTuning(
         id: "size-current",
         title: "B: accessibility sizes, up to +25 % spacing, +15 % radius (current)",
         opacity: TokenTuning.library.opacity,
         spacing: TokenTuning.library.spacing,
         cornerRadius: TokenTuning.library.cornerRadius
      ),
      .textSize(
         id: "size-strong", title: "C: accessibility sizes, up to +50 % spacing, +30 % radius",
         spacingMax: 1.5, radiusMax: 1.3, firstGrowingSize: .accessibility1
      ),
      .textSize(
         id: "size-early", title: "D: from xLarge on, up to +25 % spacing, +15 % radius",
         spacingMax: 1.25, radiusMax: 1.15, firstGrowingSize: .xLarge
      ),
   ]

   /// Grows a value in even steps from `firstGrowingSize` up to `maxFactor` at `.accessibility5`,
   /// rounded to 0.5 points without passing the cap, like HandySwiftUI's own `adjusted` functions.
   static func scaled(_ value: CGFloat, for size: DynamicTypeSize, maxFactor: CGFloat, firstGrowingSize: DynamicTypeSize) -> CGFloat {
      let sizes = DynamicTypeSize.allCases
      guard
         maxFactor > 1,
         let first = sizes.firstIndex(of: firstGrowingSize),
         let current = sizes.firstIndex(of: size),
         current >= first
      else { return value }

      let factor = 1 + (maxFactor - 1) * CGFloat(current - first + 1) / CGFloat(sizes.count - first)
      let cap = value * maxFactor + 0.000_001
      let rounded = (value * factor * 2).rounded() / 2
      return rounded <= cap ? rounded : (cap * 2).rounded(.down) / 2
   }

   private static func contrast(id: String, title: String, formula: @escaping @Sendable (OpacityToken) -> Double) -> TokenTuning {
      TokenTuning(
         id: id,
         title: title,
         opacity: { token, _ in formula(token) },
         spacing: TokenTuning.library.spacing,
         cornerRadius: TokenTuning.library.cornerRadius
      )
   }

   private static func textSize(
      id: String, title: String, spacingMax: CGFloat, radiusMax: CGFloat, firstGrowingSize: DynamicTypeSize
   ) -> TokenTuning {
      TokenTuning(
         id: id,
         title: title,
         opacity: TokenTuning.library.opacity,
         spacing: { value, size in Self.scaled(value, for: size, maxFactor: spacingMax, firstGrowingSize: firstGrowingSize) },
         cornerRadius: { value, size in Self.scaled(value, for: size, maxFactor: radiusMax, firstGrowingSize: firstGrowingSize) }
      )
   }
}
