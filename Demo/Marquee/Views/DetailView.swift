import HandySwiftUI
import SwiftUI

/// The detail screen of a title: backdrop, metadata, actions, synopsis, cast and similar titles.
struct DetailView: View {
   let title: CatalogTitle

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
      FilledImage(name: self.title.backdrop ?? self.title.poster, height: Metrics.heroHeight * 0.8)
         .overlay(alignment: .bottom) {
            TokenFill(.black, .xStrong, tagAlignment: .topTrailing)
               .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
               .frame(height: Metrics.heroHeight * 0.45)
         }
         .overlay(alignment: .bottomLeading) {
            VStack(alignment: .leading, spacing: 0) {
               Text(self.title.kind.rawValue.uppercased())
                  .tokenFont(.xSmall, weight: .bold)
                  .tokenOpacity(.xStrong)
               Gap(.xxSmall)
               Text(self.title.name)
                  .tokenFont(.xxLarge, weight: .bold)
               Gap(.xSmall)
               HStack(spacing: 0) {
                  Text(self.title.ageRating)
                     .tokenFont(.xxSmall, weight: .bold)
                     .tokenPadding(.xxSmall, [.top, .bottom])
                     .tokenPadding(.xSmall, [.leading, .trailing])
                     .background { TokenFill(.white, .light) }
                     .tokenCorners(.xSmall)
                  Gap(.small, .horizontal)
                  Text(self.title.metadata)
                     .tokenFont(.small)
                  Gap(.small, .horizontal)
                  Label(String(format: "%.1f", self.title.score), systemImage: "star.fill")
                     .tokenFont(.small, weight: .semibold)
                     .foregroundStyle(.yellow)
               }
            }
            .foregroundStyle(.white)
            .tokenPadding(.medium)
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
         Label("Play", systemImage: "play.fill")
            .tokenFont(.medium, weight: .semibold)
            .frame(maxWidth: Self.buttonMaxWidth)
            .tokenPadding(.small, [.top, .bottom])
            .tokenPadding(.large, [.leading, .trailing])
            .foregroundStyle(.white)
            .background(Color.accentColor)
            .tokenCorners(.medium)
      }
      .buttonStyle(.plain)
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
      .buttonStyle(.plain)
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
