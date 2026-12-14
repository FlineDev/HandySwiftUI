import SwiftUI

/// Platform-aware spacing steps for paddings, stack spacings and gaps, from `xxSmall` to `xxLarge`.
///
/// Each step returns the value for the platform the app runs on. iPadOS and Mac Catalyst use the iOS values. The values per platform in points:
///
/// | Step      | iOS & iPadOS | macOS | tvOS | visionOS | watchOS |
/// |-----------|-------------:|------:|-----:|---------:|--------:|
/// | `xxSmall` | 4            | 4     | 8    | 6        | 2       |
/// | `xSmall`  | 8            | 6     | 16   | 10       | 4       |
/// | `small`   | 12           | 10    | 24   | 14       | 6       |
/// | `medium`  | 16           | 14    | 32   | 20       | 8       |
/// | `large`   | 24           | 20    | 44   | 28       | 12      |
/// | `xLarge`  | 32           | 28    | 56   | 36       | 16      |
/// | `xxLarge` | 48           | 40    | 72   | 52       | 20      |
///
/// ```swift
/// VStack(spacing: Spacing.small) {
///    Text("Title")
///    Text("Subtitle")
/// }
/// .padding(Spacing.medium)
/// ```
///
/// To follow the user's text size setting, pass a value through ``adjusted(_:for:)``. It keeps the value up to `.xxxLarge`
/// and grows it by at most 25 % for the accessibility sizes, so layouts breathe with larger text without wasting space:
///
/// ```swift
/// struct Card: View {
///    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
///
///    var body: some View {
///       Text("Hello")
///          .padding(Spacing.adjusted(Spacing.medium, for: self.dynamicTypeSize))
///    }
/// }
/// ```
///
/// Add your own app-specific spacings in an extension, built on the steps:
///
/// ```swift
/// extension Spacing {
///    static var cardPadding: CGFloat { Spacing.large }
/// }
/// ```
public enum Spacing {
   /// 4 on iOS, 4 on macOS, 8 on tvOS, 6 on visionOS, 2 on watchOS.
   public static var xxSmall: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 4, macOS: 4, tvOS: 8, visionOS: 6, watchOS: 2) }

   /// 8 on iOS, 6 on macOS, 16 on tvOS, 10 on visionOS, 4 on watchOS.
   public static var xSmall: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 8, macOS: 6, tvOS: 16, visionOS: 10, watchOS: 4) }

   /// 12 on iOS, 10 on macOS, 24 on tvOS, 14 on visionOS, 6 on watchOS.
   public static var small: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 12, macOS: 10, tvOS: 24, visionOS: 14, watchOS: 6) }

   /// 16 on iOS, 14 on macOS, 32 on tvOS, 20 on visionOS, 8 on watchOS.
   public static var medium: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 16, macOS: 14, tvOS: 32, visionOS: 20, watchOS: 8) }

   /// 24 on iOS, 20 on macOS, 44 on tvOS, 28 on visionOS, 12 on watchOS.
   public static var large: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 24, macOS: 20, tvOS: 44, visionOS: 28, watchOS: 12) }

   /// 32 on iOS, 28 on macOS, 56 on tvOS, 36 on visionOS, 16 on watchOS.
   public static var xLarge: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 32, macOS: 28, tvOS: 56, visionOS: 36, watchOS: 16) }

   /// 48 on iOS, 40 on macOS, 72 on tvOS, 52 on visionOS, 20 on watchOS.
   public static var xxLarge: CGFloat { Platform.designTokenPlatform.designTokenValue(iOS: 48, macOS: 40, tvOS: 72, visionOS: 52, watchOS: 20) }

   /// Adapts a spacing to the user's text size setting.
   ///
   /// The value stays unchanged up to `.xxxLarge`. For the five accessibility sizes it grows in even steps
   /// up to 1.25 times at `.accessibility5`, rounded to 0.5 points without passing that cap. For example, 16 becomes 17 at `.accessibility1` and 20 at `.accessibility5`.
   ///
   /// - Parameters:
   ///   - value: The spacing to adapt, usually one of the steps such as ``medium``.
   ///   - dynamicTypeSize: The current text size, read via `@Environment(\.dynamicTypeSize)`.
   /// - Returns: The spacing to use for this text size.
   public static func adjusted(_ value: CGFloat, for dynamicTypeSize: DynamicTypeSize) -> CGFloat {
      dynamicTypeSize.scaledLength(value, maxFactor: 1.25)
   }
}

#if DEBUG
   extension Spacing {
      /// The ``Spacing/xxSmall`` value on the given platform, for previews and tests.
      static func xxSmall(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 4, macOS: 4, tvOS: 8, visionOS: 6, watchOS: 2)
      }

      /// The ``Spacing/xSmall`` value on the given platform, for previews and tests.
      static func xSmall(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 8, macOS: 6, tvOS: 16, visionOS: 10, watchOS: 4)
      }

      /// The ``Spacing/small`` value on the given platform, for previews and tests.
      static func small(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 12, macOS: 10, tvOS: 24, visionOS: 14, watchOS: 6)
      }

      /// The ``Spacing/medium`` value on the given platform, for previews and tests.
      static func medium(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 16, macOS: 14, tvOS: 32, visionOS: 20, watchOS: 8)
      }

      /// The ``Spacing/large`` value on the given platform, for previews and tests.
      static func large(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 24, macOS: 20, tvOS: 44, visionOS: 28, watchOS: 12)
      }

      /// The ``Spacing/xLarge`` value on the given platform, for previews and tests.
      static func xLarge(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 32, macOS: 28, tvOS: 56, visionOS: 36, watchOS: 16)
      }

      /// The ``Spacing/xxLarge`` value on the given platform, for previews and tests.
      static func xxLarge(for platform: Platform) -> CGFloat {
         platform.designTokenValue(iOS: 48, macOS: 40, tvOS: 72, visionOS: 52, watchOS: 20)
      }
   }

   /// Shows all spacing steps as bars, one column per platform, adapted to the environment's text size.
   struct SpacingTokensPreview: View {
      @Environment(\.dynamicTypeSize) private var dynamicTypeSize

      var platforms: [Platform] = [.designTokenPlatform]

      private static let steps: [(name: String, value: (Platform) -> CGFloat)] = [
         ("xxSmall", Spacing.xxSmall(for:)), ("xSmall", Spacing.xSmall(for:)), ("small", Spacing.small(for:)), ("medium", Spacing.medium(for:)),
         ("large", Spacing.large(for:)), ("xLarge", Spacing.xLarge(for:)), ("xxLarge", Spacing.xxLarge(for:)),
      ]

      var body: some View {
         HStack(alignment: .top, spacing: 20) {
            ForEach(self.platforms, id: \.self) { platform in
               VStack(alignment: .leading, spacing: 6) {
                  DesignTokenCaption(text: platform.designTokenName)
                  ForEach(Self.steps, id: \.name) { step in
                     let value = Spacing.adjusted(step.value(platform), for: self.dynamicTypeSize)
                     HStack(spacing: 6) {
                        Text(verbatim: "\(step.name) \(String(format: "%g", value))")
                           .font(.system(size: 11).monospacedDigit())
                           .foregroundStyle(.secondary)
                           .frame(width: 84, alignment: .leading)
                        Rectangle()
                           .fill(.tint)
                           .frame(width: value, height: 10)
                     }
                  }
               }
               .frame(width: 180, alignment: .leading)
            }
         }
      }
   }

   #Preview("Light & Dark") {
      DesignTokenLightAndDark { SpacingTokensPreview() }
   }

   #Preview("All Platforms") {
      DesignTokenLightAndDark { SpacingTokensPreview(platforms: Platform.designTokenPlatforms) }
   }

   #Preview("Dynamic Type") {
      VStack(alignment: .leading, spacing: 24) {
         SpacingTokensPreview(platforms: Platform.designTokenPlatforms)
         SpacingTokensPreview(platforms: Platform.designTokenPlatforms).environment(\.dynamicTypeSize, .accessibility5)
      }
      .padding()
   }
#endif
