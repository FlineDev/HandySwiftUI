import SwiftUI

/// Platform-aware corner radius steps for cards, buttons, images and other rounded shapes, from `xSmall` to `xLarge`.
///
/// Each step returns the value for the platform the app runs on. iPadOS and Mac Catalyst use the iOS values. The values per platform in points:
///
/// | Step     | iOS & iPadOS | macOS | tvOS | visionOS | watchOS |
/// |----------|-------------:|------:|-----:|---------:|--------:|
/// | `xSmall` | 4            | 4     | 8    | 6        | 4       |
/// | `small`  | 8            | 6     | 12   | 10       | 6       |
/// | `medium` | 12           | 10    | 18   | 14       | 10      |
/// | `large`  | 16           | 14    | 24   | 20       | 14      |
/// | `xLarge` | 24           | 20    | 32   | 28       | 18      |
///
/// ```swift
/// Image("Cover")
///    .clipShape(.rect(cornerRadius: CornerRadius.medium))
/// ```
///
/// There is no step for fully rounded ends: use `Capsule()` or `.clipShape(.capsule)`, which stay round at any size.
///
/// Like ``Spacing``, the steps stay the same at every text size.
///
/// Add your own app-specific radii in an extension, built on the steps:
///
/// ```swift
/// extension CornerRadius {
///    static var card: CGFloat { CornerRadius.large }
/// }
/// ```
public enum CornerRadius {
   /// 4 on iOS, 4 on macOS, 8 on tvOS, 6 on visionOS, 4 on watchOS.
   public static var xSmall: CGFloat { Step.xSmall.value(for: .designTokenPlatform) }

   /// 8 on iOS, 6 on macOS, 12 on tvOS, 10 on visionOS, 6 on watchOS.
   public static var small: CGFloat { Step.small.value(for: .designTokenPlatform) }

   /// 12 on iOS, 10 on macOS, 18 on tvOS, 14 on visionOS, 10 on watchOS.
   public static var medium: CGFloat { Step.medium.value(for: .designTokenPlatform) }

   /// 16 on iOS, 14 on macOS, 24 on tvOS, 20 on visionOS, 14 on watchOS.
   public static var large: CGFloat { Step.large.value(for: .designTokenPlatform) }

   /// 24 on iOS, 20 on macOS, 32 on tvOS, 28 on visionOS, 18 on watchOS.
   public static var xLarge: CGFloat { Step.xLarge.value(for: .designTokenPlatform) }

   /// The single table of values per platform that the public steps and the debug helpers read.
   enum Step {
      case xSmall, small, medium, large, xLarge

      func value(for platform: Platform) -> CGFloat {
         switch self {
         case .xSmall: platform.designTokenValue(iOS: 4, macOS: 4, tvOS: 8, visionOS: 6, watchOS: 4)
         case .small: platform.designTokenValue(iOS: 8, macOS: 6, tvOS: 12, visionOS: 10, watchOS: 6)
         case .medium: platform.designTokenValue(iOS: 12, macOS: 10, tvOS: 18, visionOS: 14, watchOS: 10)
         case .large: platform.designTokenValue(iOS: 16, macOS: 14, tvOS: 24, visionOS: 20, watchOS: 14)
         case .xLarge: platform.designTokenValue(iOS: 24, macOS: 20, tvOS: 32, visionOS: 28, watchOS: 18)
         }
      }
   }
}

#if DEBUG
   extension CornerRadius {
      /// The ``CornerRadius/xSmall`` value on the given platform, for previews and tests.
      static func xSmall(for platform: Platform) -> CGFloat { Step.xSmall.value(for: platform) }

      /// The ``CornerRadius/small`` value on the given platform, for previews and tests.
      static func small(for platform: Platform) -> CGFloat { Step.small.value(for: platform) }

      /// The ``CornerRadius/medium`` value on the given platform, for previews and tests.
      static func medium(for platform: Platform) -> CGFloat { Step.medium.value(for: platform) }

      /// The ``CornerRadius/large`` value on the given platform, for previews and tests.
      static func large(for platform: Platform) -> CGFloat { Step.large.value(for: platform) }

      /// The ``CornerRadius/xLarge`` value on the given platform, for previews and tests.
      static func xLarge(for platform: Platform) -> CGFloat { Step.xLarge.value(for: platform) }
   }

   /// Shows all corner radius steps as rounded rectangles, one column per platform.
   struct CornerRadiusTokensPreview: View {
      var platforms: [Platform] = [.designTokenPlatform]

      private static let steps: [(name: String, value: (Platform) -> CGFloat)] = [
         ("xSmall", CornerRadius.xSmall(for:)), ("small", CornerRadius.small(for:)), ("medium", CornerRadius.medium(for:)),
         ("large", CornerRadius.large(for:)), ("xLarge", CornerRadius.xLarge(for:)),
      ]

      var body: some View {
         HStack(alignment: .top, spacing: 20) {
            ForEach(self.platforms, id: \.self) { platform in
               VStack(alignment: .leading, spacing: 8) {
                  DesignTokenCaption(text: platform.designTokenName)
                  ForEach(Self.steps, id: \.name) { step in
                     let value = step.value(platform)
                     HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: value)
                           .fill(.tint.opacity(Opacity.light))
                           .strokeBorder(.tint, lineWidth: 1)
                           .frame(width: 80, height: 80)
                        Text(verbatim: "\(step.name)\n\(String(format: "%g", value))")
                           .font(.system(size: 11).monospacedDigit())
                           .foregroundStyle(.secondary)
                     }
                  }
               }
               .frame(width: 140, alignment: .leading)
            }
         }
      }
   }

   #Preview("Light & Dark") {
      DesignTokenLightAndDark { CornerRadiusTokensPreview() }
   }

   #Preview("All Platforms") {
      DesignTokenLightAndDark { CornerRadiusTokensPreview(platforms: Platform.designTokenPlatforms) }
   }
#endif
