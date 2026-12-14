import HandySwiftUI
import SwiftUI

/// Image sizes per platform. They are content sizes, not design tokens.
///
/// `imageAbovePanel` is the strip of backdrop above the text of a header. The header grows with its text, not with the image.
enum Metrics {
   #if os(tvOS)
      static let imageAbovePanel: CGFloat = 140
      static let episodeWidth: CGFloat = 320
      static let posterWidth: CGFloat = 220
      static let wideWidth: CGFloat = 400
      static let compactWidth: CGFloat = 160
      static let readableWidth: CGFloat = 1100
   #elseif os(visionOS)
      static let imageAbovePanel: CGFloat = 70
      static let episodeWidth: CGFloat = 220
      static let posterWidth: CGFloat = 150
      static let wideWidth: CGFloat = 280
      static let compactWidth: CGFloat = 110
      static let readableWidth: CGFloat = 760
   #elseif os(macOS)
      static let imageAbovePanel: CGFloat = 60
      static let episodeWidth: CGFloat = 200
      static let posterWidth: CGFloat = 140
      static let wideWidth: CGFloat = 260
      static let compactWidth: CGFloat = 100
      static let readableWidth: CGFloat = 680
   #else
      static let imageAbovePanel: CGFloat = 110
      static let episodeWidth: CGFloat = 136
      static let posterWidth: CGFloat = 120
      static let wideWidth: CGFloat = 230
      static let compactWidth: CGFloat = 88
      static let readableWidth: CGFloat = .infinity
   #endif
}

/// The start screen: a hero banner of the featured title and rows of posters.
struct HomeView: View {
   var body: some View {
      ScrollView {
         VStack(alignment: .leading, spacing: 0) {
            HeroBanner(title: Catalog.featured)
            Gap(.large)
            Shelf(heading: "Trending Now", titles: Catalog.trending, style: .poster)
            Gap(.large)
            Shelf(heading: "Continue Watching", titles: Catalog.continueWatching, style: .wide)
            Gap(.large)
            Shelf(heading: "Top Picks for You", titles: Catalog.topPicks, style: .compact)
            Gap(.xLarge)
         }
      }
      .scrollIndicators(.hidden)
      #if os(iOS)
         .ignoresSafeArea(edges: .top)
         .toolbarVisibility(.hidden, for: .navigationBar)
      #endif
   }
}

/// The featured title over its backdrop, with a scrim and a translucent info panel.
struct HeroBanner: View {
   let title: CatalogTitle

   var body: some View {
      VStack(alignment: .leading, spacing: 0) {
         Color.clear.frame(height: Metrics.imageAbovePanel)
         self.infoPanel
            .tokenPadding(.medium)
            .frame(maxWidth: Metrics.readableWidth * 0.75, alignment: .leading)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .background {
         Backdrop(name: self.title.backdrop ?? self.title.poster)
            .overlay {
               TokenFill(.black, .strong, tagAlignment: .topTrailing)
                  .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
            }
      }
      .environment(\.colorScheme, .dark)
   }

   private var infoPanel: some View {
      VStack(alignment: .leading, spacing: 0) {
         Text(verbatim: "NEW SEASON")
            .tokenFont(.xxSmall, weight: .bold)
            .tokenPadding(.xxSmall, [.top, .bottom])
            .tokenPadding(.xSmall, [.leading, .trailing])
            .background { TokenFill(.white, .light) }
            .tokenCorners(.xSmall)
         Gap(.small)
         Text(self.title.name)
            .tokenFont(.xxLarge, weight: .bold)
         Gap(.xxSmall)
         Text(self.title.metadata)
            .tokenFont(.small)
            .tokenOpacity(.xStrong)
         Gap(.small)
         Text(self.title.synopsis)
            .tokenFont(.small)
            .lineLimit(2)
            .tokenOpacity(.xxStrong)
         Gap(.medium)
         ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
               PlayButton()
               Gap(.small, .horizontal)
               SecondaryButton(title: "My List", systemImage: "plus")
            }
            VStack(alignment: .leading, spacing: 0) {
               PlayButton()
               Gap(.small)
               SecondaryButton(title: "My List", systemImage: "plus")
            }
         }
      }
      .foregroundStyle(.white)
      .tokenPadding(.medium)
      .background { TokenFill(.black, .medium, tagAlignment: .topTrailing) }
      .tokenCorners(.large)
   }
}

/// The filled main action.
struct PlayButton: View {
   var title = "Play"

   var body: some View {
      Button {} label: {
         Label(self.title, systemImage: "play.fill")
            .tokenFont(.medium, weight: .semibold)
            .tokenPadding(.xSmall, [.top, .bottom])
            .tokenPadding(.medium, [.leading, .trailing])
            .foregroundStyle(.black)
            .background(.white)
            .tokenCorners(.medium)
      }
      .buttonStyle(ActionButtonStyle())
   }
}

/// A translucent secondary action next to ``PlayButton``.
struct SecondaryButton: View {
   let title: String
   let systemImage: String

   var body: some View {
      Button {} label: {
         Label(self.title, systemImage: self.systemImage)
            .tokenFont(.medium, weight: .semibold)
            .tokenPadding(.xSmall, [.top, .bottom])
            .tokenPadding(.medium, [.leading, .trailing])
            .foregroundStyle(.white)
            .background { TokenFill(.white, .light, tagAlignment: .bottomTrailing) }
            .tokenCorners(.medium)
      }
      .buttonStyle(ActionButtonStyle())
   }
}

/// A button style that keeps the label's own colors and shows focus by lifting the label, because the plain style on tvOS
/// replaces the background of a focused button and can hide its text.
struct ActionButtonStyle: ButtonStyle {
   func makeBody(configuration: Configuration) -> some View {
      FocusLift(isPressed: configuration.isPressed) { configuration.label }
   }

   private struct FocusLift<Label: View>: View {
      let isPressed: Bool
      @ViewBuilder let label: Label

      @Environment(\.isFocused) private var isFocused

      var body: some View {
         self.label
            .scaleEffect(self.isFocused ? 1.08 : 1)
            .opacity(self.isPressed ? 0.7 : 1)
            .shadow(color: .black.opacity(self.isFocused ? Opacity.light : 0), radius: Spacing.small, y: Spacing.xSmall)
            .animation(.snappy, value: self.isFocused)
      }
   }
}

/// A horizontal row of titles with a heading.
struct Shelf: View {
   enum Style {
      case poster, wide, compact
   }

   let heading: String
   let titles: [CatalogTitle]
   let style: Style

   var body: some View {
      VStack(alignment: .leading, spacing: 0) {
         Text(self.heading)
            .tokenFont(.large, weight: .bold)
            .tokenPadding(.medium, [.leading, .trailing])
         Gap(.small)
         ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
               ForEach(Array(self.titles.enumerated()), id: \.element.id) { index, title in
                  if index > 0 {
                     Gap(.small, .horizontal)
                  }
                  NavigationLink(value: title) {
                     self.card(for: title)
                  }
                  #if os(tvOS)
                     .buttonStyle(.borderless)
                  #else
                     .buttonStyle(.plain)
                  #endif
               }
            }
            .tokenPadding(.medium, [.leading, .trailing])
         }
         .scrollIndicators(.hidden)
         .scrollClipDisabled()
      }
   }

   @ViewBuilder
   private func card(for title: CatalogTitle) -> some View {
      switch self.style {
      case .poster:
         PosterCard(title: title, width: Metrics.posterWidth, radius: .medium, showsCaption: true)
      case .compact:
         PosterCard(title: title, width: Metrics.compactWidth, radius: .small, showsCaption: false)
      case .wide:
         WideCard(title: title)
      }
   }
}

/// A poster with an optional caption below.
struct PosterCard: View {
   let title: CatalogTitle
   let width: CGFloat
   let radius: RadiusToken
   let showsCaption: Bool

   var body: some View {
      VStack(alignment: .leading, spacing: 0) {
         Image(self.title.poster)
            .resizable()
            .aspectRatio(2 / 3, contentMode: .fill)
            .frame(width: self.width, height: self.width * 1.5)
            .tokenCorners(self.radius)
         if self.showsCaption {
            Gap(.xSmall)
            Text(self.title.name)
               .tokenFont(.small, weight: .semibold)
               .lineLimit(1)
            Text(verbatim: "\(self.title.year) · \(self.title.genres[0])")
               .tokenFont(.xSmall)
               .foregroundStyle(.secondary)
               .lineLimit(1)
         }
      }
      .frame(width: self.width, alignment: .leading)
   }
}

/// A wide backdrop card with a progress bar, for titles the user started.
struct WideCard: View {
   let title: CatalogTitle

   private var progress: CGFloat {
      CGFloat(self.title.name.count % 7 + 2) / 10
   }

   var body: some View {
      VStack(alignment: .leading, spacing: 0) {
         Image(self.title.backdrop ?? self.title.poster)
            .resizable()
            .aspectRatio(16 / 9, contentMode: .fill)
            .frame(width: Metrics.wideWidth, height: Metrics.wideWidth * 9 / 16)
            .overlay(alignment: .bottom) {
               ZStack(alignment: .leading) {
                  TokenFill(color: .white, token: .medium, shape: Capsule(), tagAlignment: .bottomTrailing)
                  Capsule().fill(.white)
                     .frame(width: (Metrics.wideWidth - Spacing.small * 2) * self.progress)
               }
               .frame(height: Spacing.xxSmall)
               .tokenPadding(.small)
            }
            .tokenCorners(.large)
         Gap(.xSmall)
         Text(self.title.name)
            .tokenFont(.small, weight: .semibold)
            .lineLimit(1)
         Text(verbatim: self.title.kind == .series ? "S1 · E3" : "42 min left")
            .tokenFont(.xSmall)
            .foregroundStyle(.secondary)
      }
      .frame(width: Metrics.wideWidth, alignment: .leading)
   }
}

/// An image that fills the space of the view it backs and crops what does not fit, without changing that view's size.
struct Backdrop: View {
   let name: String

   var body: some View {
      Color.clear
         .overlay {
            Image(self.name)
               .resizable()
               .aspectRatio(contentMode: .fill)
         }
         .clipped()
   }
}
