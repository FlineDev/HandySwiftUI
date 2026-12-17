import Foundation

/// A film or series in the invented catalog of the demo app.
struct CatalogTitle: Identifiable, Hashable {
   enum Kind: String {
      case film = "Film"
      case series = "Series"
   }

   let id: String
   let name: String
   let kind: Kind
   let year: Int
   let genres: [String]
   let length: String
   let ageRating: String
   let score: Double
   let synopsis: String
   let cast: [String]
   let backdrop: String?

   var poster: String { "Poster\(self.id)" }

   var metadata: String {
      ([String(self.year)] + self.genres.prefix(2) + [self.length]).joined(separator: " · ")
   }
}

/// An episode of a series.
struct Episode: Identifiable, Hashable {
   let number: Int
   let name: String
   let minutes: Int
   let still: String
   let synopsis: String

   var id: Int { self.number }
}

enum Catalog {
   static let titles: [CatalogTitle] = [
      CatalogTitle(
         id: "NeonTide", name: "Neon Tide", kind: .series, year: 2025, genres: ["Sci-Fi", "Thriller"], length: "2 Seasons",
         ageRating: "16+", score: 8.7,
         synopsis: "When the sea swallows the lower city, a salvage pilot finds a signal under the water that someone wants buried forever.",
         cast: ["Maren Solis", "Elena Vance", "Darius Kane", "Sora Takahashi"], backdrop: "BackdropNeonTide"
      ),
      CatalogTitle(
         id: "HarborLights", name: "Harbor Lights", kind: .film, year: 2021, genres: ["Period Drama"], length: "1 h 52 min",
         ageRating: "12+", score: 8.1,
         synopsis: "Cornwall, 1957. A lighthouse keeper's widow and her estranged son spend one stormy winter keeping the old beacon alive.",
         cast: ["Clara Whitmore", "Thomas Hale", "Margaret Baines", "Arthur Fenwick"], backdrop: "BackdropHarborLights"
      ),
      CatalogTitle(
         id: "GlassOrchard", name: "The Glass Orchard", kind: .series, year: 2023, genres: ["Fantasy", "Adventure"], length: "3 Seasons",
         ageRating: "12+", score: 8.4,
         synopsis: "Two siblings follow a trail of singing glass leaves into an orchard that only grows under a full moon, and find a kingdom that forgot them.",
         cast: ["Clara Vance", "Tobias Wren", "Maren Holt", "Elena Frost"], backdrop: "BackdropGlassOrchard"
      ),
      CatalogTitle(
         id: "SummitFever", name: "Summit Fever", kind: .film, year: 2024, genres: ["Adventure", "Thriller"], length: "1 h 58 min",
         ageRating: "12+", score: 7.9,
         synopsis: "Four climbers, one unnamed ridge and a storm that arrives two days early.",
         cast: ["Kaia Brenner", "Lukas Ott", "Pema Dolkar", "Ines Molla"], backdrop: "BackdropSummitFever"
      ),
      CatalogTitle(
         id: "SignalLost", name: "Signal Lost", kind: .film, year: 2022, genres: ["Horror"], length: "1 h 41 min",
         ageRating: "18+", score: 7.2,
         synopsis: "A radio operator alone in the Arctic hears her own voice on a frequency nobody has used in forty years.",
         cast: ["Freya Holm", "Martin Lusk", "Abebe Tadesse"], backdrop: nil
      ),
      CatalogTitle(
         id: "AshfordStreet", name: "Kings of Ashford Street", kind: .film, year: 2020, genres: ["Crime", "Drama"], length: "2 h 18 min",
         ageRating: "16+", score: 8.3,
         synopsis: "Three brothers run the last honest pub on a street the mob already owns.",
         cast: ["Callum Reid", "Theo Marchetti", "Owen Byrne"], backdrop: nil
      ),
      CatalogTitle(
         id: "LoveRescheduled", name: "Love, Rescheduled", kind: .film, year: 2024, genres: ["Romantic Comedy"], length: "1 h 46 min",
         ageRating: "6+", score: 7.0,
         synopsis: "A wedding planner who never misses a deadline keeps running into the one guest who ruins every schedule.",
         cast: ["Lena Hartley", "Marco Bellini", "June Park"], backdrop: nil
      ),
      CatalogTitle(
         id: "PaperKites", name: "Pip and the Paper Kites", kind: .film, year: 2023, genres: ["Animation", "Family"], length: "1 h 31 min",
         ageRating: "All", score: 7.6,
         synopsis: "A small girl and a curious fox build a kite big enough to carry a whole town's wishes.",
         cast: ["Milo Grant", "Ada Sun", "Peter Vos"], backdrop: nil
      ),
      CatalogTitle(
         id: "LastOrbit", name: "The Last Orbit", kind: .film, year: 2022, genres: ["Sci-Fi", "Drama"], length: "2 h 2 min",
         ageRating: "12+", score: 7.8,
         synopsis: "The final crew of a retiring space station has ninety minutes to decide who goes home first.",
         cast: ["Hana Sato", "Elias Berg", "Grace Mbeki"], backdrop: nil
      ),
      CatalogTitle(
         id: "CopperCanyon", name: "Copper Canyon Run", kind: .film, year: 2019, genres: ["Western"], length: "2 h 11 min",
         ageRating: "12+", score: 7.3,
         synopsis: "A mail rider races a dust storm across the canyon to deliver one last letter before the railroad arrives.",
         cast: ["Wes Calloway", "Rosa Medina", "Hank Doyle"], backdrop: nil
      ),
      CatalogTitle(
         id: "MidnightBakery", name: "Midnight Bakery", kind: .series, year: 2024, genres: ["Comedy"], length: "3 Seasons",
         ageRating: "6+", score: 8.2,
         synopsis: "The only bakery in town that opens at midnight serves bread, gossip and second chances to the night shift.",
         cast: ["Lotte Vink", "Samir Haddad", "Nell Avery"], backdrop: nil
      ),
      CatalogTitle(
         id: "Ironwood", name: "Ironwood", kind: .series, year: 2023, genres: ["Mystery", "Thriller"], length: "2 Seasons",
         ageRating: "16+", score: 8.3,
         synopsis: "Every autumn someone walks into the Ironwood forest with a lantern. This year, someone walks out.",
         cast: ["Saoirse Kane", "Felix Moreau", "Ruth Adeyemi"], backdrop: nil
      ),
   ]

   /// The episodes of the first season of ``seriesShowcase``.
   static let episodes: [Episode] = [
      Episode(number: 1, name: "The Moonlit Gate", minutes: 54, still: "StillGlassOrchard1",
              synopsis: "On the night of the harvest moon, the siblings follow a sound no one else in the village can hear."),
      Episode(number: 2, name: "Leaves That Sing", minutes: 49, still: "StillGlassOrchard2",
              synopsis: "A single glass leaf starts to hum a song their late mother used to sing."),
      Episode(number: 3, name: "The Keeper", minutes: 51, still: "StillGlassOrchard3",
              synopsis: "The orchard's keeper offers the siblings a way home, at a price only one of them can pay."),
      Episode(number: 4, name: "The Crystal Bridge", minutes: 58, still: "StillGlassOrchard4",
              synopsis: "With the moon waning, the siblings have to cross the bridge before the orchard disappears for another year."),
   ]

   static let featured = titles[0]
   static let detailShowcase = titles[1]
   static let seriesShowcase = titles[2]

   static var trending: [CatalogTitle] { Array(self.titles[4...]) + Array(self.titles[..<4]) }
   static var continueWatching: [CatalogTitle] { self.titles.filter { $0.backdrop != nil }.reversed() }
   static var topPicks: [CatalogTitle] { self.titles.reversed() }

   static func title(id: String) -> CatalogTitle? {
      self.titles.first { $0.id == id }
   }
}
