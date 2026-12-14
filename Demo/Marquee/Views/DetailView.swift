import HandySwiftUI
import SwiftUI

/// The detail screen of a title: backdrop, metadata, actions, synopsis, episodes of a series, cast and similar titles.
struct DetailView: View {
   let title: CatalogTitle

   @Environment(\.colorScheme) private var colorScheme
   @Environment(\.colorSchemeContrast) private var contrast

   var body: some View {
      ScrollView {
         VStack(alignment: .leading, spacing: 0) {
            self.header
            VStack(alignment: .leading, spacing: 0) {
               Gap(.medium)
               self.actions
               Gap(.large)
               Text(self.title.synopsis)
                  .tokenFont(.medium)
                  .fixedSize(horizontal: false, vertical: true)
               Gap(.large)
               if self.title.kind == .series {
                  EpisodeList(episodes: Catalog.episodes)
                  Gap(.large)
               }
               Text(verbatim: "Cast")
                  .tokenFont(.large, weight: .bold)
               Gap(.small)
               self.cast
            }
            .frame(maxWidth: Metrics.readableWidth, alignment: .leading)
            .tokenPadding(.medium, [.leading, .trailing])
            Gap(.xLarge)
            Shelf(heading: "More Like This", titles: Catalog.titles.filter { $0.id != self.title.id }, style: .compact)
            Gap(.xLarge)
         }
      }
      .scrollIndicators(.hidden)
      #if os(iOS)
         .ignoresSafeArea(edges: .top)
         .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
         .navigationBarTitleDisplayMode(.inline)
      #endif
   }

   private var header: some View {
      VStack(alignment: .leading, spacing: 0) {
         Color.clear.frame(height: Metrics.imageAbovePanel)
         VStack(alignment: .leading, spacing: 0) {
            Text(self.title.kind.rawValue.uppercased())
               .tokenFont(.xSmall, weight: .bold)
               .tokenOpacity(.xStrong)
            Gap(.xxSmall)
            Text(self.title.name)
               .tokenFont(.xxLarge, weight: .bold)
            Gap(.xxSmall)
            Text(self.title.metadata)
               .tokenFont(.small)
            Gap(.xSmall)
            HStack(spacing: 0) {
               Text(self.title.ageRating)
                  .tokenFont(.xxSmall, weight: .bold)
                  .tokenPadding(.xxSmall, [.top, .bottom])
                  .tokenPadding(.xSmall, [.leading, .trailing])
                  .background { TokenFill(.white, .light) }
                  .tokenCorners(.xSmall)
               Gap(.small, .horizontal)
               Label(String(format: "%.1f", self.title.score), systemImage: "star.fill")
                  .tokenFont(.small, weight: .semibold)
                  .foregroundStyle(.yellow)
            }
         }
         .foregroundStyle(.white)
         .tokenPadding(.medium)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .background {
         Backdrop(name: self.title.backdrop ?? self.title.poster)
            .overlay {
               TokenFill(.black, .xStrong, tagAlignment: .topTrailing)
                  .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
            }
      }
      .environment(\.colorScheme, .dark)
   }

   /// Play and Trailer side by side, or stacked when large text does not fit next to each other.
   private var actions: some View {
      ViewThatFits(in: .horizontal) {
         HStack(spacing: 0) {
            self.playButton
            Gap(.small, .horizontal)
            self.trailerButton
         }
         VStack(alignment: .leading, spacing: 0) {
            self.playButton
            Gap(.small)
            self.trailerButton
         }
      }
   }

   private var playButton: some View {
      Button {} label: {
         Label(self.title.kind == .series ? "Play S1 · E1" : "Play", systemImage: "play.fill")
            .tokenFont(.medium, weight: .semibold)
            .frame(maxWidth: Self.buttonMaxWidth)
            .tokenPadding(.small, [.top, .bottom])
            .tokenPadding(.large, [.leading, .trailing])
            .foregroundStyle(self.onAccent)
            .background(Color.accentColor)
            .tokenCorners(.medium)
      }
      .buttonStyle(ActionButtonStyle())
   }

   /// White text on the accent color. With Increase Contrast in dark mode the system lightens the accent, so the text turns black to keep its contrast.
   private var onAccent: Color {
      self.contrast == .increased && self.colorScheme == .dark ? .black : .white
   }

   private var trailerButton: some View {
      Button {} label: {
         Label("Trailer", systemImage: "film")
            .tokenFont(.medium, weight: .semibold)
            .frame(maxWidth: Self.buttonMaxWidth)
            .tokenPadding(.small, [.top, .bottom])
            .tokenPadding(.large, [.leading, .trailing])
            .foregroundStyle(Color.accentColor)
            .background { TokenFill(.accentColor, .light) }
            .tokenCorners(.medium)
      }
      .buttonStyle(ActionButtonStyle())
   }

   private var cast: some View {
      ScrollView(.horizontal) {
         HStack(spacing: 0) {
            ForEach(Array(self.title.cast.enumerated()), id: \.offset) { index, name in
               if index > 0 {
                  Gap(.small, .horizontal)
               }
               CastChip(name: name)
            }
         }
      }
      .scrollIndicators(.hidden)
      .scrollClipDisabled()
   }

   private static var buttonMaxWidth: CGFloat? {
      #if os(iOS)
         .infinity
      #else
         nil
      #endif
   }
}

/// A cast member with initials in a tinted circle.
struct CastChip: View {
   let name: String

   private var initials: String {
      self.name.split(separator: " ").compactMap(\.first).map(String.init).joined()
   }

   var body: some View {
      HStack(spacing: 0) {
         Text(self.initials)
            .tokenFont(.xSmall, weight: .bold)
            .foregroundStyle(Color.accentColor)
            .tokenPadding(.xSmall)
            .background { TokenFill(color: .accentColor, token: .light, shape: Circle(), tagAlignment: .bottom) }
         Gap(.xSmall, .horizontal)
         Text(self.name)
            .tokenFont(.small)
            .lineLimit(1)
      }
      .tokenPadding(.xxSmall, [.top, .bottom, .leading])
      .tokenPadding(.small, .trailing)
      .background { TokenFill(.primary, .xxLight) }
      .tokenCorners(.xLarge)
   }
}
