import SwiftUI

/// Opacity levels for tinted backgrounds, overlays, dividers and dimmed content, from `xxLight` to `xxStrong`.
///
/// | Level      | Opacity |
/// |------------|--------:|
/// | `xxLight`  | 0.05    |
/// | `xLight`   | 0.10    |
/// | `light`    | 0.18    |
/// | `medium`   | 0.35    |
/// | `strong`   | 0.60    |
/// | `xStrong`  | 0.75    |
/// | `xxStrong` | 0.90    |
///
/// ```swift
/// Text("Selected")
///    .padding(Spacing.small)
///    .background(.tint.opacity(Opacity.light), in: .rect(cornerRadius: CornerRadius.small))
/// ```
///
/// To follow the user's Increase Contrast setting, use ``SwiftUICore/View/adaptiveOpacity(_:)`` on a view, or pass a value
/// through ``adjusted(_:for:)``. With increased contrast, each level is raised to the power of 0.75, for example `light` (0.18) becomes 0.28.
/// Faint levels get clearly stronger and the levels stay apart.
///
/// A level applied to a color or style, such as `.tint.opacity(Opacity.light)`, does not react to Increase Contrast by itself.
/// Read `@Environment(\.colorSchemeContrast)` there and pass the level through ``adjusted(_:for:)``:
///
/// ```swift
/// struct SelectedBadge: View {
///    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
///
///    var body: some View {
///       Text("Selected")
///          .background(.tint.opacity(Opacity.adjusted(Opacity.light, for: self.colorSchemeContrast)))
///    }
/// }
/// ```
///
/// Text on a tinted fill of its own color, such as blue text on a blue background, needs contrast to that fill more than the fill
/// needs contrast to what lies behind it. Use the low levels (`xxLight` to `light`) for such fills.
///
/// For text and symbols on system surfaces, prefer the hierarchical styles `.primary`, `.secondary`, `.tertiary` and `.quaternary`.
/// They already adapt to light and dark mode, Increase Contrast and vibrancy.
public enum Opacity {
   /// 0.05: barely visible tints, such as a hover or zebra-stripe background.
   public static let xxLight: Double = 0.05

   /// 0.10: subtle tinted backgrounds.
   public static let xLight: Double = 0.10

   /// 0.18: tinted backgrounds of selected or highlighted elements.
   public static let light: Double = 0.18

   /// 0.35: borders, dividers and disabled content.
   public static let medium: Double = 0.35

   /// 0.60: dimming overlays behind sheets or popups.
   public static let strong: Double = 0.60

   /// 0.75: scrims that keep text readable on top of images.
   public static let xStrong: Double = 0.75

   /// 0.90: nearly opaque surfaces that only hint at what lies behind.
   public static let xxStrong: Double = 0.90

   /// Adapts an opacity to the user's Increase Contrast setting.
   ///
   /// With `.standard` contrast the value stays unchanged. With `.increased` contrast it is raised to the power of 0.75,
   /// for example ``xxLight`` (0.05) becomes 0.106, ``light`` (0.18) becomes 0.276 and ``xxStrong`` (0.90) becomes 0.924.
   ///
   /// - Parameters:
   ///   - value: The opacity to adapt, usually one of the levels such as ``light``.
   ///   - contrast: The current contrast, read via `@Environment(\.colorSchemeContrast)`.
   /// - Returns: The opacity to use for this contrast.
   public static func adjusted(_ value: Double, for contrast: ColorSchemeContrast) -> Double {
      switch contrast {
      case .increased: pow(value, 0.75)
      default: value
      }
   }
}

struct AdaptiveOpacityModifier: ViewModifier {
   @Environment(\.colorSchemeContrast) private var colorSchemeContrast

   let value: Double

   func body(content: Content) -> some View {
      content.opacity(Opacity.adjusted(self.value, for: self.colorSchemeContrast))
   }
}

extension View {
   /// Sets the opacity of this view, raised when the user turned on Increase Contrast.
   ///
   /// With standard contrast this is the same as `.opacity(value)`. With increased contrast the value is raised to the power of 0.75,
   /// see ``Opacity/adjusted(_:for:)``.
   ///
   /// ```swift
   /// Divider()
   ///    .adaptiveOpacity(Opacity.medium)
   /// ```
   ///
   /// - Parameter value: The opacity to use with standard contrast, usually one of the ``Opacity`` levels.
   /// - Returns: A view with the opacity adapted to the current contrast setting.
   public func adaptiveOpacity(_ value: Double) -> some View {
      self.modifier(AdaptiveOpacityModifier(value: value))
   }
}

#if DEBUG
   /// Shows all opacity levels as swatches, with standard and increased contrast side by side.
   ///
   /// The contrast is passed in because `colorSchemeContrast` cannot be set in the environment.
   struct OpacityTokensPreview: View {
      var contrasts: [ColorSchemeContrast] = [.standard, .increased]

      private static let levels: [(name: String, value: Double)] = [
         ("xxLight", Opacity.xxLight), ("xLight", Opacity.xLight), ("light", Opacity.light), ("medium", Opacity.medium),
         ("strong", Opacity.strong), ("xStrong", Opacity.xStrong), ("xxStrong", Opacity.xxStrong),
      ]

      var body: some View {
         HStack(alignment: .top, spacing: 20) {
            ForEach(self.contrasts, id: \.self) { contrast in
               VStack(alignment: .leading, spacing: 6) {
                  DesignTokenCaption(text: contrast == .increased ? "Increased Contrast" : "Standard Contrast")
                  ForEach(Self.levels, id: \.name) { level in
                     let value = Opacity.adjusted(level.value, for: contrast)
                     HStack(spacing: 8) {
                        Rectangle().fill(.primary.opacity(value)).frame(width: 36, height: 24)
                        Rectangle().fill(.tint.opacity(value)).frame(width: 36, height: 24)
                        Text(verbatim: "\(level.name) \(String(format: "%.2f", value))")
                           .font(.system(size: 11).monospacedDigit())
                           .foregroundStyle(.secondary)
                     }
                  }
               }
               .frame(width: 180, alignment: .leading)
            }
         }
      }
   }

   #Preview("Light & Dark") {
      DesignTokenLightAndDark { OpacityTokensPreview(contrasts: [.standard]) }
   }

   #Preview("Standard vs Increased Contrast") {
      DesignTokenLightAndDark { OpacityTokensPreview() }
   }
#endif
