import HandySwiftUI
import SwiftUI

/// The detail screen of a title: backdrop, metadata, actions, synopsis, episodes of a series, cast and similar titles.
struct DetailView: View {
   let title: CatalogTitle

   @Environment(\.colorScheme) private var colorScheme
   @Environment(\.colorSchemeContrast) private var contrast
   #if os(tvOS)
      @FocusState private var isTrailerFocused: Bool
   #endif

   private static let wideLayoutWidth: CGFloat = 800

   var body: some View {
      ArtworkScrollView { width, artworkInsets in
         let isWide = width >= Self.wideLayoutWidth
         VStack(alignment: .leading, spacing: 0) {
            self.header(isWide: isWide, artworkInsets: artworkInsets)
            VStack(alignment: .leading, spacing: 0) {
               if isWide {
                  Gap(.large)
               } else {
                  Gap(.medium)
                  self.actions(overArtwork: false)
                  Gap(.large)
                  self.synopsis
                  Gap(.large)
               }
               if self.title.kind == .series {
                  EpisodeList(episodes: Catalog.episodes)
                  #if os(tvOS)
                     .frame(maxWidth: .infinity, alignment: .leading)
                     .focusSection()
                  #endif
                  Gap(.large)
               }
               Text(verbatim: "Cast")
                  .tokenFont(.large, weight: .bold)
               Gap(.small)
               self.cast
            }
            .frame(maxWidth: isWide ? .infinity : Metrics.readableWidth, alignment: .leading)
            .shelfInset()
            Gap(.large)
            Shelf(heading: "More Like This", titles: Catalog.titles.filter { $0.id != self.title.id }, style: .compact)
            Gap(.xLarge)
         }
      }
      #if os(iOS)
         .toolbarBackground(Color.clear, for: .navigationBar)
         .toolbarBackgroundVisibility(.visible, for: .navigationBar)
         .toolbarColorScheme(.dark, for: .navigationBar)
         .navigationBarTitleDisplayMode(.inline)
      #endif
   }

   private func header(isWide: Bool, artworkInsets: EdgeInsets) -> some View {
      VStack(alignment: .leading, spacing: 0) {
         Color.clear.frame(height: Metrics.imageAbovePanel)
         Group {
            if isWide {
               HStack(alignment: .bottom, spacing: Spacing.large) {
                  self.titleBlock
                     .frame(maxWidth: .infinity, alignment: .leading)
                  VStack(alignment: .leading, spacing: 0) {
                     self.synopsis
                     Gap(.medium)
                     self.actions(overArtwork: true)
                  }
                  .frame(maxWidth: Metrics.readableWidth / 2, alignment: .leading)
                  .tokenPadding(.medium)
                  .background { TokenFill(.black, .xxStrong, tagAlignment: .topTrailing) }
                  .tokenCorners(.large)
               }
               #if os(tvOS)
                  .focusSection()
               #endif
            } else {
               self.titleBlock
            }
         }
         .foregroundStyle(.white)
         .shelfInset()
         .tokenPadding(.medium, [.top, .bottom])
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .background {
         Backdrop(name: self.title.backdrop ?? self.title.poster)
            .overlay {
               TokenFill(.black, .xxStrong, tagAlignment: .topTrailing)
                  .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
            }
            .padding(artworkInsets)
      }
      .environment(\.colorScheme, .dark)
   }

   private var titleBlock: some View {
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
            AgeRatingBadge(rating: self.title.ageRating, fill: .white, opacity: .light)
            Gap(.small, .horizontal)
            Label(String(format: "%.1f", self.title.score), systemImage: "star.fill")
               .tokenFont(.small, weight: .semibold)
               .foregroundStyle(.yellow)
         }
      }
   }

   private var synopsis: some View {
      Text(self.title.synopsis)
         .tokenFont(.medium)
         .fixedSize(horizontal: false, vertical: true)
   }

   /// Play and Trailer side by side, or stacked when large text does not fit next to each other.
   private func actions(overArtwork: Bool) -> some View {
      ViewThatFits(in: .horizontal) {
         HStack(spacing: 0) {
            self.playButton
            Gap(.small, .horizontal)
            self.trailerButton(overArtwork: overArtwork)
         }
         VStack(alignment: .leading, spacing: 0) {
            self.playButton
            Gap(.small)
            self.trailerButton(overArtwork: overArtwork)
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
      .buttonStyle(.plain)
   }

   /// White text on the accent color. With Increase Contrast in dark mode the system lightens the accent, so the text turns black to keep its contrast.
   private var onAccent: Color {
      self.contrast == .increased && self.colorScheme == .dark ? .black : .white
   }

   private func trailerButton(overArtwork: Bool) -> some View {
      Button {} label: {
         Label("Trailer", systemImage: "film")
            .tokenFont(.medium, weight: .semibold)
            .frame(maxWidth: Self.buttonMaxWidth)
            .tokenPadding(.small, [.top, .bottom])
            .tokenPadding(.large, [.leading, .trailing])
            .foregroundStyle(self.trailerForeground(overArtwork: overArtwork))
            .background {
               TokenFill(overArtwork ? .white : .accentColor, .light)
            }
            .tokenCorners(.medium)
      }
      .buttonStyle(.plain)
      #if os(tvOS)
         .focused(self.$isTrailerFocused)
      #endif
   }

   private func trailerForeground(overArtwork: Bool) -> Color {
      #if os(tvOS)
         if self.isTrailerFocused { return .black }
      #endif
      return overArtwork ? .white : .onAccentFill
   }

   private var cast: some View {
      ScrollView(.horizontal) {
         HStack(spacing: 0) {
            ForEach(Array(self.title.cast.enumerated()), id: \.element) { index, name in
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
            .foregroundStyle(Color.onAccentFill)
            .tokenPadding(.xSmall)
            .background { TokenFill(color: .accentColor, token: .light, shape: Capsule(), tagAlignment: .bottom) }
         Gap(.xSmall, .horizontal)
         Text(self.name)
            .tokenFont(.small)
            .lineLimit(1)
      }
      .tokenPadding(.xxSmall, [.top, .bottom, .leading])
      .tokenPadding(.small, .trailing)
      .background { TokenFill(color: .primary, token: .xxLight, shape: Capsule()) }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(self.name)
   }
}
