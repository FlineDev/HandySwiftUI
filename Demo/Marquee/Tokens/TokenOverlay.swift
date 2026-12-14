import HandySwiftUI
import SwiftUI

/// The colors of the token overlay, one per token kind.
enum TokenOverlayStyle {
   static let spacing = Color(red: 0.0, green: 0.75, blue: 0.85)
   static let radius = Color(red: 1.0, green: 0.55, blue: 0.0)
   static let opacity = Color(red: 0.95, green: 0.2, blue: 0.6)
   static let font = Color(red: 1.0, green: 0.85, blue: 0.0)

   static var labelSize: CGFloat {
      #if os(tvOS)
         18
      #elseif os(visionOS)
         12
      #elseif os(macOS)
         10
      #else
         9
      #endif
   }
}

/// A small tag that names a token and its value. It is fixed in size on purpose, so it does not take part in the layout it explains.
struct TokenTag: View {
   let text: String
   let color: Color

   var body: some View {
      Text(verbatim: self.text)
         .font(.system(size: TokenOverlayStyle.labelSize, weight: .bold, design: .monospaced))
         .foregroundStyle(self.color == TokenOverlayStyle.font ? Color.black : Color.white)
         .lineLimit(1)
         .fixedSize()
         .padding(.horizontal, 3)
         .padding(.vertical, 1)
         .background(self.color, in: .rect(cornerRadius: 3))
         .environment(\.dynamicTypeSize, .large)
         .allowsHitTesting(false)
   }
}

/// An empty gap of one spacing step along an axis, tinted and labeled in overlay mode.
struct Gap: View {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let token: SpacingToken
   let axis: Axis

   init(_ token: SpacingToken, _ axis: Axis = .vertical) {
      self.token = token
      self.axis = axis
   }

   var body: some View {
      TokenReader { tokens in
         let length = tokens.spacing(self.token)
         // A horizontal gap has no height of its own, so it never stretches the row it sits in.
         Color.clear
            .frame(width: self.axis == .horizontal ? length : nil, height: self.axis == .vertical ? length : 0)
            .overlay {
               if self.showsTokenOverlay {
                  TokenOverlayStyle.spacing.opacity(0.45)
                     .frame(width: self.axis == .horizontal ? length : nil, height: self.axis == .vertical ? length : 28)
                     .overlay {
                        TokenTag(text: "\(self.token.rawValue) \(formatted(length))", color: TokenOverlayStyle.spacing)
                           .rotationEffect(self.axis == .horizontal && length < 30 ? .degrees(-90) : .zero)
                     }
                     .allowsHitTesting(false)
               }
            }
      }
   }
}

/// Paints the padding area of a view, the way the overlay shows a padding token.
private struct PaddingOverlay: View {
   let token: SpacingToken
   let length: CGFloat
   let edges: Edge.Set

   var body: some View {
      let tint = TokenOverlayStyle.spacing.opacity(0.4)
      ZStack {
         VStack(spacing: 0) {
            if self.edges.contains(.top) { tint.frame(height: self.length) }
            Spacer(minLength: 0)
            if self.edges.contains(.bottom) { tint.frame(height: self.length) }
         }
         HStack(spacing: 0) {
            if self.edges.contains(.leading) { tint.frame(width: self.length) }
            Spacer(minLength: 0)
            if self.edges.contains(.trailing) { tint.frame(width: self.length) }
         }
      }
      .overlay(alignment: self.edges.contains(.top) ? .top : .leading) {
         TokenTag(text: "\(self.token.rawValue) \(formatted(self.length))", color: TokenOverlayStyle.spacing)
      }
   }
}

/// Clips a view to a rounded rectangle, outlined and labeled in overlay mode.
private struct CornerRadiusModifier: ViewModifier {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let token: RadiusToken

   func body(content: Content) -> some View {
      TokenReader { tokens in
         let radius = tokens.radius(self.token)
         content
            .clipShape(.rect(cornerRadius: radius))
            .overlay(alignment: .topTrailing) {
               if self.showsTokenOverlay {
                  ZStack(alignment: .topTrailing) {
                     RoundedRectangle(cornerRadius: radius).strokeBorder(TokenOverlayStyle.radius, lineWidth: 2)
                     TokenTag(text: "r \(self.token.rawValue) \(formatted(radius))", color: TokenOverlayStyle.radius)
                        .padding(4)
                  }
               }
            }
      }
   }
}

/// Sets a token font, labeled with its size name in overlay mode.
private struct FontModifier: ViewModifier {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let size: Font.Size
   let weight: Font.Weight

   func body(content: Content) -> some View {
      content
         .font(self.size, weight: self.weight)
         .overlay(alignment: .topLeading) {
            if self.showsTokenOverlay {
               TokenTag(text: "Aa \(self.size.rawValue)", color: TokenOverlayStyle.font)
                  .alignmentGuide(.top) { $0[.bottom] - 2 }
            }
         }
   }
}

/// A fill of one color at an opacity level, labeled in overlay mode. Use it as a background, a scrim or a track.
struct TokenFill<S: Shape>: View {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let color: Color
   let token: OpacityToken
   let shape: S
   var tagAlignment: Alignment = .bottomTrailing

   var body: some View {
      TokenReader { tokens in
         let opacity = tokens.opacity(self.token)
         self.shape.fill(self.color.opacity(opacity))
            .overlay(alignment: self.tagAlignment) {
               if self.showsTokenOverlay {
                  TokenTag(text: "α \(self.token.rawValue) \(formatted(opacity))", color: TokenOverlayStyle.opacity)
                     .padding(2)
               }
            }
      }
   }
}

extension TokenFill where S == Rectangle {
   init(_ color: Color, _ token: OpacityToken, tagAlignment: Alignment = .bottomTrailing) {
      self.init(color: color, token: token, shape: Rectangle(), tagAlignment: tagAlignment)
   }
}

/// Fades a view to an opacity level, labeled in overlay mode.
private struct OpacityModifier: ViewModifier {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let token: OpacityToken

   func body(content: Content) -> some View {
      TokenReader { tokens in
         let opacity = tokens.opacity(self.token)
         content
            .opacity(opacity)
            .overlay(alignment: .trailing) {
               if self.showsTokenOverlay {
                  TokenTag(text: "α \(self.token.rawValue) \(formatted(opacity))", color: TokenOverlayStyle.opacity)
                     .alignmentGuide(.trailing) { $0[.leading] - 4 }
               }
            }
      }
   }
}

extension View {
   /// Pads the view by a spacing step on the given edges; overlay mode tints the padding area.
   func tokenPadding(_ token: SpacingToken, _ edges: Edge.Set = .all) -> some View {
      TokenPaddingView(content: self, token: token, edges: edges)
   }

   /// Rounds the corners of the view with a corner radius step.
   func tokenCorners(_ token: RadiusToken) -> some View {
      self.modifier(CornerRadiusModifier(token: token))
   }

   /// Sets the font to a `Font.Size` step.
   func tokenFont(_ size: Font.Size, weight: Font.Weight = .regular) -> some View {
      self.modifier(FontModifier(size: size, weight: weight))
   }

   /// Sets the opacity of the view to an opacity level.
   func tokenOpacity(_ token: OpacityToken) -> some View {
      self.modifier(OpacityModifier(token: token))
   }
}

private struct TokenPaddingView<Content: View>: View {
   @Environment(\.showsTokenOverlay) private var showsTokenOverlay

   let content: Content
   let token: SpacingToken
   let edges: Edge.Set

   var body: some View {
      TokenReader { tokens in
         let length = tokens.spacing(self.token)
         self.content
            .padding(self.edges, length)
            .overlay {
               if self.showsTokenOverlay {
                  PaddingOverlay(token: self.token, length: length, edges: self.edges)
                     .allowsHitTesting(false)
               }
            }
      }
   }
}
