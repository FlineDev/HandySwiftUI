import SwiftUI

extension Font {
   /// Font sizes from `xxSmall` to `xxLarge`, each backed by a Dynamic Type text style so text follows the user's text size setting.
   ///
   /// A size only sets how large the text is. Weight and design stay separate, so you can combine them freely
   /// with ``sized(_:weight:design:)`` or ``SwiftUICore/View/font(_:weight:design:)``:
   ///
   /// | Size      | Text style                                 |
   /// |-----------|--------------------------------------------|
   /// | `xxSmall` | `.caption2`                                |
   /// | `xSmall`  | `.caption`                                 |
   /// | `small`   | `.subheadline`                             |
   /// | `medium`  | `.body`                                    |
   /// | `large`   | `.title3`                                  |
   /// | `xLarge`  | `.title`                                   |
   /// | `xxLarge` | `.largeTitle` (`.title` on tvOS)           |
   ///
   /// On macOS the text styles have fixed sizes, because macOS has no Dynamic Type setting. The sizes still differ from each other there.
   ///
   /// ```swift
   /// Text("Welcome")
   ///    .font(.xLarge, weight: .bold)
   /// ```
   ///
   /// Build your app's semantic presets on top of the sizes:
   ///
   /// ```swift
   /// extension Font {
   ///    static let cardTitle: Font = .sized(.large, weight: .semibold)
   ///    static let cardDetail: Font = .sized(.small)
   /// }
   /// ```
   public enum Size: String, CaseIterable, Sendable {
      /// Backed by the `.caption2` text style.
      case xxSmall

      /// Backed by the `.caption` text style.
      case xSmall

      /// Backed by the `.subheadline` text style.
      case small

      /// Backed by the `.body` text style.
      case medium

      /// Backed by the `.title3` text style.
      case large

      /// Backed by the `.title` text style.
      case xLarge

      /// Backed by the `.largeTitle` text style, or `.title` on tvOS where large titles are reserved for navigation.
      case xxLarge

      /// The Dynamic Type text style that sets this size.
      var textStyle: Font.TextStyle {
         switch self {
         case .xxSmall: .caption2
         case .xSmall: .caption
         case .small: .subheadline
         case .medium: .body
         case .large: .title3
         case .xLarge: .title
         case .xxLarge:
            #if os(tvOS)
               .title
            #else
               .largeTitle
            #endif
         }
      }
   }

   /// Returns a system font of the given size that scales with the user's text size setting.
   ///
   /// Unlike the text style fonts such as `.title`, the weight is always set explicitly (`.regular` by default),
   /// so every size has the same weight unless you ask for another one.
   ///
   /// - Parameters:
   ///   - size: How large the text is, see ``Size``.
   ///   - weight: The weight of the font. Defaults to `.regular`.
   ///   - design: The design of the font. Defaults to `.default`.
   /// - Returns: A font that follows Dynamic Type.
   public static func sized(_ size: Size, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
      .system(size.textStyle, design: design, weight: weight)
   }
}

extension View {
   /// Sets the font of this view to the given ``SwiftUICore/Font/Size``, which follows the user's text size setting.
   ///
   /// ```swift
   /// Text("Welcome")
   ///    .font(.xLarge, weight: .bold)
   /// ```
   ///
   /// - Parameters:
   ///   - size: How large the text is, see ``SwiftUICore/Font/Size``.
   ///   - weight: The weight of the font. Defaults to `.regular`.
   ///   - design: The design of the font. Defaults to `.default`.
   /// - Returns: A view using the sized font.
   public func font(_ size: Font.Size, weight: Font.Weight = .regular, design: Font.Design = .default) -> some View {
      self.font(.sized(size, weight: weight, design: design))
   }
}

extension Text {
   /// Sets the font of this text to the given ``SwiftUICore/Font/Size``, which follows the user's text size setting.
   ///
   /// Returns a `Text`, so the result can still be combined with other texts using `+`.
   ///
   /// - Parameters:
   ///   - size: How large the text is, see ``SwiftUICore/Font/Size``.
   ///   - weight: The weight of the font. Defaults to `.regular`.
   ///   - design: The design of the font. Defaults to `.default`.
   /// - Returns: A text using the sized font.
   public func font(_ size: Font.Size, weight: Font.Weight = .regular, design: Font.Design = .default) -> Text {
      self.font(.sized(size, weight: weight, design: design))
   }
}

#if DEBUG
   /// Shows all font sizes with their text style, as rendered on the current platform with the environment's text size.
   struct FontSizeTokensPreview: View {
      var body: some View {
         VStack(alignment: .leading, spacing: 8) {
            ForEach(Font.Size.allCases, id: \.self) { size in
               HStack(alignment: .firstTextBaseline, spacing: 12) {
                  Text(verbatim: "\(size.rawValue) · \(size.textStyle)")
                     .font(.system(size: 11).monospacedDigit())
                     .foregroundStyle(.secondary)
                     .frame(width: 140, alignment: .leading)
                  Text(verbatim: "Design Tokens")
                     .font(size)
                     .foregroundStyle(.primary)
                  Text(verbatim: "Bold")
                     .font(size, weight: .bold)
                     .foregroundStyle(.primary)
               }
            }
         }
         .fixedSize()
      }
   }

   #Preview("Light & Dark") {
      DesignTokenLightAndDark { FontSizeTokensPreview() }
   }

   #Preview("Dynamic Type") {
      HStack(alignment: .top, spacing: 24) {
         FontSizeTokensPreview()
         FontSizeTokensPreview().environment(\.dynamicTypeSize, .accessibility3)
      }
      .padding()
   }
#endif
