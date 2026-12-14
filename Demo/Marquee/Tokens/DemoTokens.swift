import HandySwiftUI
import SwiftUI

/// The spacing steps of HandySwiftUI, named so the token overlay can label them.
enum SpacingToken: String, CaseIterable {
   case xxSmall, xSmall, small, medium, large, xLarge, xxLarge

   var value: CGFloat {
      switch self {
      case .xxSmall: Spacing.xxSmall
      case .xSmall: Spacing.xSmall
      case .small: Spacing.small
      case .medium: Spacing.medium
      case .large: Spacing.large
      case .xLarge: Spacing.xLarge
      case .xxLarge: Spacing.xxLarge
      }
   }
}

/// The corner radius steps of HandySwiftUI, named so the token overlay can label them.
enum RadiusToken: String, CaseIterable {
   case xSmall, small, medium, large, xLarge

   var value: CGFloat {
      switch self {
      case .xSmall: CornerRadius.xSmall
      case .small: CornerRadius.small
      case .medium: CornerRadius.medium
      case .large: CornerRadius.large
      case .xLarge: CornerRadius.xLarge
      }
   }
}

/// The opacity levels of HandySwiftUI, named so the token overlay can label them.
enum OpacityToken: String, CaseIterable {
   case xxLight, xLight, light, medium, strong, xStrong, xxStrong

   var value: Double {
      switch self {
      case .xxLight: Opacity.xxLight
      case .xLight: Opacity.xLight
      case .light: Opacity.light
      case .medium: Opacity.medium
      case .strong: Opacity.strong
      case .xStrong: Opacity.xStrong
      case .xxStrong: Opacity.xxStrong
      }
   }
}

extension EnvironmentValues {
   /// Whether the views draw the token overlay: tinted gaps, outlined corners and labels for opacities and font sizes.
   @Entry var showsTokenOverlay = false
}

/// Reads the environment once and resolves token values for a view.
struct ResolvedTokens {
   let contrast: ColorSchemeContrast

   func spacing(_ token: SpacingToken) -> CGFloat { token.value }
   func radius(_ token: RadiusToken) -> CGFloat { token.value }
   func opacity(_ token: OpacityToken) -> Double { Opacity.adjusted(token.value, for: self.contrast) }
}

/// Resolves the token values from the environment and passes them to its content.
struct TokenReader<Content: View>: View {
   @Environment(\.colorSchemeContrast) private var contrast

   @ViewBuilder let content: (ResolvedTokens) -> Content

   var body: some View {
      self.content(ResolvedTokens(contrast: self.contrast))
   }
}

func formatted(_ value: Double) -> String {
   value == value.rounded() ? String(format: "%.0f", value) : String(format: value * 10 == (value * 10).rounded() ? "%.1f" : "%.2f", value)
}
