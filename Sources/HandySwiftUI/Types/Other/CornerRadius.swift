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
/// To follow the user's text size setting, pass a value through ``adjusted(_:for:)``. It keeps the value up to `.xxxLarge`
/// and grows it by at most 15 % for the accessibility sizes, so corners match larger content without turning into circles.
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
   public static var xSmall: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 4, macOS: 4, tvOS: 8, visionOS: 6, watchOS: 4) }

   /// 8 on iOS, 6 on macOS, 12 on tvOS, 10 on visionOS, 6 on watchOS.
   public static var small: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 8, macOS: 6, tvOS: 12, visionOS: 10, watchOS: 6) }

   /// 12 on iOS, 10 on macOS, 18 on tvOS, 14 on visionOS, 10 on watchOS.
   public static var medium: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 12, macOS: 10, tvOS: 18, visionOS: 14, watchOS: 10) }

   /// 16 on iOS, 14 on macOS, 24 on tvOS, 20 on visionOS, 14 on watchOS.
   public static var large: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 16, macOS: 14, tvOS: 24, visionOS: 20, watchOS: 14) }

   /// 24 on iOS, 20 on macOS, 32 on tvOS, 28 on visionOS, 18 on watchOS.
   public static var xLarge: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 24, macOS: 20, tvOS: 32, visionOS: 28, watchOS: 18) }

   /// Adapts a corner radius to the user's text size setting.
   ///
   /// The value stays unchanged up to `.xxxLarge`. For the five accessibility sizes it grows in even steps
   /// up to 1.15 times at `.accessibility5`, rounded to 0.5 points without passing that cap. For example, 12 becomes 13.5 at `.accessibility5`.
   ///
   /// - Parameters:
   ///   - value: The corner radius to adapt, usually one of the steps such as ``medium``.
   ///   - dynamicTypeSize: The current text size, read via `@Environment(\.dynamicTypeSize)`.
   /// - Returns: The corner radius to use for this text size.
   public static func adjusted(_ value: CGFloat, for dynamicTypeSize: DynamicTypeSize) -> CGFloat {
      dynamicTypeSize.scaledLength(value, maxFactor: 1.15)
   }
}

#if DEBUG
   extension CornerRadius {
      /// The ``CornerRadius/xSmall`` value on the given platform, for previews and tests.
      static func xSmall(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 4, macOS: 4, tvOS: 8, visionOS: 6, watchOS: 4)
      }

      /// The ``CornerRadius/small`` value on the given platform, for previews and tests.
      static func small(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 8, macOS: 6, tvOS: 12, visionOS: 10, watchOS: 6)
      }

      /// The ``CornerRadius/medium`` value on the given platform, for previews and tests.
      static func medium(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 12, macOS: 10, tvOS: 18, visionOS: 14, watchOS: 10)
      }

      /// The ``CornerRadius/large`` value on the given platform, for previews and tests.
      static func large(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 16, macOS: 14, tvOS: 24, visionOS: 20, watchOS: 14)
      }

      /// The ``CornerRadius/xLarge`` value on the given platform, for previews and tests.
      static func xLarge(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 24, macOS: 20, tvOS: 32, visionOS: 28, watchOS: 18)
      }
   }

   /// Shows all corner radius steps as rounded rectangles, one column per platform, adapted to the environment's text size.
   struct CornerRadiusTokensPreview: View {
      @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
                     let value = CornerRadius.adjusted(step.value(platform), for: self.dynamicTypeSize)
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

   #Preview("Dynamic Type") {
      VStack(alignment: .leading, spacing: 24) {
         CornerRadiusTokensPreview(platforms: Platform.designTokenPlatforms)
         CornerRadiusTokensPreview(platforms: Platform.designTokenPlatforms).environment(\.dynamicTypeSize, .accessibility5)
      }
      .padding()
   }
#endif
