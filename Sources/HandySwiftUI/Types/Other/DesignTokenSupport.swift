import SwiftUI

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
