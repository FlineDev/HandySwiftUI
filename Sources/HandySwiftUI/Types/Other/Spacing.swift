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
/// The steps stay the same at every text size. Text grows with Dynamic Type, the space around it does not.
/// Support the regular text sizes up to `.xxxLarge`, for example with `.dynamicTypeSize(...DynamicTypeSize.xxxLarge)` at the root.
/// If you support the accessibility sizes, change the layout for them, such as stacking side-by-side content, instead of growing the spacing.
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
   public static var xxSmall: CGFloat {
      #if os(iOS)
         4
      #elseif os(tvOS)
         8
      #elseif os(visionOS)
         6
      #elseif os(watchOS)
         2
      #else
         4
      #endif
   }

   /// 8 on iOS, 6 on macOS, 16 on tvOS, 10 on visionOS, 4 on watchOS.
   public static var xSmall: CGFloat {
      #if os(iOS)
         8
      #elseif os(tvOS)
         16
      #elseif os(visionOS)
         10
      #elseif os(watchOS)
         4
      #else
         6
      #endif
   }

   /// 12 on iOS, 10 on macOS, 24 on tvOS, 14 on visionOS, 6 on watchOS.
   public static var small: CGFloat {
      #if os(iOS)
         12
      #elseif os(tvOS)
         24
      #elseif os(visionOS)
         14
      #elseif os(watchOS)
         6
      #else
         10
      #endif
   }

   /// 16 on iOS, 14 on macOS, 32 on tvOS, 20 on visionOS, 8 on watchOS.
   public static var medium: CGFloat {
      #if os(iOS)
         16
      #elseif os(tvOS)
         32
      #elseif os(visionOS)
         20
      #elseif os(watchOS)
         8
      #else
         14
      #endif
   }

   /// 24 on iOS, 20 on macOS, 44 on tvOS, 28 on visionOS, 12 on watchOS.
   public static var large: CGFloat {
      #if os(iOS)
         24
      #elseif os(tvOS)
         44
      #elseif os(visionOS)
         28
      #elseif os(watchOS)
         12
      #else
         20
      #endif
   }

   /// 32 on iOS, 28 on macOS, 56 on tvOS, 36 on visionOS, 16 on watchOS.
   public static var xLarge: CGFloat {
      #if os(iOS)
         32
      #elseif os(tvOS)
         56
      #elseif os(visionOS)
         36
      #elseif os(watchOS)
         16
      #else
         28
      #endif
   }

   /// 48 on iOS, 40 on macOS, 72 on tvOS, 52 on visionOS, 20 on watchOS.
   public static var xxLarge: CGFloat {
      #if os(iOS)
         48
      #elseif os(tvOS)
         72
      #elseif os(visionOS)
         52
      #elseif os(watchOS)
         20
      #else
         40
      #endif
   }
}

#if DEBUG
   /// Shows all spacing steps of the current platform as bars.
   struct SpacingTokensPreview: View {
      private static let steps: [(name: String, value: CGFloat)] = [
         ("xxSmall", Spacing.xxSmall), ("xSmall", Spacing.xSmall), ("small", Spacing.small), ("medium", Spacing.medium),
         ("large", Spacing.large), ("xLarge", Spacing.xLarge), ("xxLarge", Spacing.xxLarge),
      ]

      var body: some View {
         VStack(alignment: .leading, spacing: 6) {
            ForEach(Self.steps, id: \.name) { step in
               HStack(spacing: 6) {
                  Text(verbatim: "\(step.name) \(String(format: "%g", step.value))")
                     .font(.system(size: 11).monospacedDigit())
                     .foregroundStyle(.secondary)
                     .frame(width: 84, alignment: .leading)
                  Rectangle()
                     .fill(.tint)
                     .frame(width: step.value, height: 10)
               }
            }
         }
         .frame(width: 180, alignment: .leading)
      }
   }

   #Preview("Light & Dark") {
      DesignTokenLightAndDark { SpacingTokensPreview() }
   }
#endif
