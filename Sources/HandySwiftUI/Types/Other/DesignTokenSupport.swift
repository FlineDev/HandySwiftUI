import SwiftUI

extension Platform {
   /// The platform whose design token values apply to the running operating system.
   ///
   /// iPhone and iPad share their token values, so unlike ``Platform/current`` this needs no main actor.
   /// Other platforms (Linux, Windows) use the macOS values.
   static var designTokenPlatform: Platform {
      #if os(iOS)
         return .phone
      #elseif os(tvOS)
         return .tv
      #elseif os(visionOS)
         return .vision
      #elseif os(watchOS)
         return .watch
      #else
         return .mac
      #endif
   }

   /// The five platforms that have their own design token values, in the order the tables in the docs list them.
   static let designTokenPlatforms: [Platform] = [.phone, .mac, .tv, .vision, .watch]

   /// Picks the design token value for this platform. iPhone and iPad share the iOS value, a PC uses the macOS value.
   func designTokenValue<Value>(iOS: Value, macOS: Value, tvOS: Value, visionOS: Value, watchOS: Value) -> Value {
      switch self {
      case .phone, .pad: iOS
      case .mac, .pc: macOS
      case .tv: tvOS
      case .vision: visionOS
      case .watch: watchOS
      }
   }

   /// The name of the operating system that the design token docs use for this platform.
   var designTokenName: String {
      self.designTokenValue(iOS: "iOS", macOS: "macOS", tvOS: "tvOS", visionOS: "visionOS", watchOS: "watchOS")
   }
}

extension DynamicTypeSize {
   /// Scales a length gently for the accessibility text sizes: unchanged up to `.xxxLarge`,
   /// then growing in five even steps up to `maxFactor` at `.accessibility5`, rounded to 0.5 points. When rounding up would pass `value * maxFactor`, it rounds down instead.
   func scaledLength(_ value: CGFloat, maxFactor: CGFloat) -> CGFloat {
      let accessibilityLevel: CGFloat =
         switch self {
         case .accessibility1: 1
         case .accessibility2: 2
         case .accessibility3: 3
         case .accessibility4: 4
         case .accessibility5: 5
         default: 0
         }
      guard accessibilityLevel > 0 else { return value }

      let factor = 1 + (maxFactor - 1) * accessibilityLevel / 5
      let rounded = (value * factor * 2).rounded() / 2
      // The tolerance keeps float noise such as 20 * 1.15 = 22.999… from pushing an exact cap of 23 down to 22.5
      let cap = value * maxFactor + 0.000_001
      return rounded <= cap ? rounded : (cap * 2).rounded(.down) / 2
   }
}

#if DEBUG
   /// Shows the same content in light and dark mode side by side, on a white and a black background.
   struct DesignTokenLightAndDark<Content: View>: View {
      let colorSchemes: [ColorScheme]
      let content: Content

      init(_ colorSchemes: [ColorScheme] = [.light, .dark], @ViewBuilder content: () -> Content) {
         self.colorSchemes = colorSchemes
         self.content = content()
      }

      var body: some View {
         HStack(spacing: 0) {
            ForEach(self.colorSchemes, id: \.self) { colorScheme in
               self.content
                  .padding(16)
                  .background(colorScheme == .dark ? Color.black : Color.white)
                  .environment(\.colorScheme, colorScheme)
            }
         }
         .fixedSize()
      }
   }

   /// A small caption used as a column or section title in the design token previews.
   struct DesignTokenCaption: View {
      let text: String

      var body: some View {
         Text(verbatim: self.text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.primary)
      }
   }
#endif
