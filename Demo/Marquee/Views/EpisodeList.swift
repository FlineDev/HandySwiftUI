import HandySwiftUI
import SwiftUI

/// The seasons of a series as chips and the episodes of the selected season.
struct EpisodeList: View {
   let episodes: [Episode]

   @State private var season = 1

   var body: some View {
      VStack(alignment: .leading, spacing: 0) {
         Text(verbatim: "Episodes")
            .tokenFont(.large, weight: .bold)
         Gap(.small)
         HStack(spacing: 0) {
            ForEach(1...3, id: \.self) { season in
               if season > 1 {
                  Gap(.xSmall, .horizontal)
               }
               SeasonChip(season: season, isSelected: season == self.season) { self.season = season }
            }
         }
         Gap(.medium)
         ForEach(Array(self.episodes.enumerated()), id: \.element.id) { index, episode in
            if index > 0 {
               Gap(.medium)
            }
            EpisodeRow(episode: episode, progress: index == 0 ? 0.6 : nil)
         }
      }
   }
}

/// A season to pick: tinted when selected, faint otherwise.
struct SeasonChip: View {
   let season: Int
   let isSelected: Bool
   let action: () -> Void

   var body: some View {
      Button(action: self.action) {
         Text(verbatim: "Season \(self.season)")
            .tokenFont(.small, weight: .semibold)
            .foregroundStyle(self.isSelected ? Color.onAccentFill : .primary)
            .tokenPadding(.xSmall, [.top, .bottom])
            .tokenPadding(.medium, [.leading, .trailing])
            .background {
               if self.isSelected {
                  TokenFill(color: .accentColor, token: .light, shape: Capsule(), tagAlignment: .bottom)
               } else {
                  TokenFill(color: .primary, token: .xxLight, shape: Capsule(), tagAlignment: .bottom)
               }
            }
      }
      .buttonStyle(.plain)
   }
}

/// An episode with its still, number, length and a short synopsis.
struct EpisodeRow: View {
   let episode: Episode
   let progress: CGFloat?

   var body: some View {
      HStack(alignment: .top, spacing: 0) {
         Image(self.episode.still)
            .resizable()
            .aspectRatio(16 / 9, contentMode: .fill)
            .frame(width: Metrics.episodeWidth, height: Metrics.episodeWidth * 9 / 16)
            .overlay(alignment: .bottom) {
               if let progress = self.progress {
                  ZStack(alignment: .leading) {
                     TokenFill(color: .white, token: .medium, shape: Capsule(), tagAlignment: .bottomTrailing)
                     Capsule().fill(.white)
                        .frame(width: (Metrics.episodeWidth - Spacing.xSmall * 2) * progress)
                  }
                  .frame(height: Spacing.xxSmall)
                  .tokenPadding(.xSmall)
               }
            }
            .tokenCorners(.medium)
         Gap(.small, .horizontal)
         VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(self.episode.number). \(self.episode.name)")
               .tokenFont(.small, weight: .semibold)
               .lineLimit(1)
            Gap(.xxSmall)
            Label("\(self.episode.minutes) min", systemImage: "clock")
               .tokenFont(.xxSmall, weight: .semibold)
               .foregroundStyle(.primary)
               .tokenPadding(.xxSmall)
               .background { TokenFill(color: .primary, token: .xxLight, shape: Capsule(), tagAlignment: .trailing) }
            Gap(.xxSmall)
            Text(self.episode.synopsis)
               .tokenFont(.xSmall)
               .foregroundStyle(.secondary)
               .lineLimit(2)
         }
      }
   }
}
