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

enum Catalog {
   static let titles: [CatalogTitle] = [
      CatalogTitle(
         id: "NeonTide", name: "Neon Tide", kind: .series, year: 2025, genres: ["Sci-Fi", "Thriller"], length: "2 Seasons",
         ageRating: "16+", score: 8.7,
         synopsis: "When the sea swallows the lower city, a salvage pilot finds a signal under the water that someone wants buried forever.",
         cast: ["Mara Lindqvist", "Tobi Okafor", "Rhea Castell", "Jun Arata"], backdrop: "BackdropNeonTide"
      ),
      CatalogTitle(
         id: "HarborLights", name: "Harbor Lights", kind: .film, year: 2021, genres: ["Drama"], length: "1 h 52 min",
         ageRating: "12+", score: 8.1,
         synopsis: "A retired lighthouse keeper and her estranged son spend one stormy winter restoring the old beacon, and the family it once kept together.",
         cast: ["Elin Marsh", "Daniel Roe", "Ana Pereira", "Colm Fairley"], backdrop: "BackdropHarborLights"
      ),
      CatalogTitle(
         id: "GlassOrchard", name: "The Glass Orchard", kind: .film, year: 2023, genres: ["Fantasy", "Adventure"], length: "2 h 4 min",
         ageRating: "12+", score: 7.9,
         synopsis: "Two siblings follow a trail of singing glass leaves into an orchard that only grows under a full moon.",
         cast: ["Ivy Calder", "Noah Brandt", "Selma Hart", "Ozan Demir"], backdrop: "BackdropGlassOrchard"
      ),
      CatalogTitle(
         id: "SummitFever", name: "Summit Fever", kind: .film, year: 2024, genres: ["Documentary"], length: "1 h 38 min",
         ageRating: "6+", score: 8.4,
         synopsis: "Four climbers attempt an unnamed ridge in a single season, and learn what turning back really costs.",
         cast: ["Kaia Brenner", "Lukas Ott", "Pema Sherpa", "Ines Molla"], backdrop: "BackdropSummitFever"
      ),
      CatalogTitle(
         id: "SignalLost", name: "Signal Lost", kind: .film, year: 2022, genres: ["Sci-Fi", "Thriller"], length: "1 h 47 min",
         ageRating: "16+", score: 7.6,
         synopsis: "A radio operator alone in the arctic hears her own voice on a frequency nobody has used in forty years.",
         cast: ["Freya Holm", "Martin Lusk", "Abebe Tadesse"], backdrop: nil
      ),
      CatalogTitle(
         id: "CopperCanyon", name: "Copper Canyon Run", kind: .film, year: 2019, genres: ["Western", "Adventure"], length: "2 h 11 min",
         ageRating: "12+", score: 7.3,
         synopsis: "A mail rider races a dust storm across the canyon to deliver one last letter before the railroad arrives.",
         cast: ["Wes Calloway", "Rosa Medina", "Hank Doyle"], backdrop: nil
      ),
      CatalogTitle(
         id: "MidnightBakery", name: "Midnight Bakery", kind: .series, year: 2024, genres: ["Comedy"], length: "3 Seasons",
         ageRating: "6+", score: 8.2,
         synopsis: "The only bakery in town that opens at midnight serves bread, gossip and second chances to the night shift.",
         cast: ["Lotte Vink", "Samir Haddad", "June Park"], backdrop: nil
      ),
      CatalogTitle(
         id: "DeepBlueArchive", name: "Deep Blue Archive", kind: .series, year: 2020, genres: ["Documentary"], length: "1 Season",
         ageRating: "All", score: 8.0,
         synopsis: "Divers and historians explore sunken libraries, harbors and ships to recover the stories the sea kept.",
         cast: ["Nadia Ferro", "Kwame Asante"], backdrop: nil
      ),
      CatalogTitle(
         id: "PaperKites", name: "Paper Kites", kind: .film, year: 2018, genres: ["Family"], length: "1 h 31 min",
         ageRating: "All", score: 7.1,
         synopsis: "A kite-making contest turns a sleepy hill town into a summer of rivalry, friendship and very windy days.",
         cast: ["Milo Grant", "Ada Sun", "Peter Vos"], backdrop: nil
      ),
      CatalogTitle(
         id: "LastOrbit", name: "The Last Orbit", kind: .film, year: 2022, genres: ["Sci-Fi", "Drama"], length: "2 h 2 min",
         ageRating: "12+", score: 7.8,
         synopsis: "The final crew of a retiring space station has ninety minutes to decide who goes home first.",
         cast: ["Hana Sato", "Elias Berg", "Grace Mbeki"], backdrop: nil
      ),
      CatalogTitle(
         id: "WildSaffron", name: "Wild Saffron", kind: .film, year: 2021, genres: ["Romance"], length: "1 h 44 min",
         ageRating: "12+", score: 7.4,
         synopsis: "A chef returns to her grandmother's saffron farm for one harvest and stays for a second.",
         cast: ["Leyla Arslan", "Tomas Reyes", "Mira Kohl"], backdrop: nil
      ),
      CatalogTitle(
         id: "Ironwood", name: "Ironwood", kind: .series, year: 2023, genres: ["Mystery"], length: "2 Seasons",
         ageRating: "16+", score: 8.3,
         synopsis: "Every autumn someone walks into the Ironwood forest with a lantern. This year, someone walks out.",
         cast: ["Saoirse Kane", "Felix Moreau", "Ruth Adeyemi"], backdrop: nil
      ),
   ]

   static let featured = titles[0]
   static let detailShowcase = titles[1]

   static var trending: [CatalogTitle] { Array(self.titles[4...]) + Array(self.titles[..<4]) }
   static var continueWatching: [CatalogTitle] { self.titles.filter { $0.backdrop != nil }.reversed() }
   static var topPicks: [CatalogTitle] { self.titles.reversed() }

   static func title(id: String) -> CatalogTitle? {
      self.titles.first { $0.id == id }
   }
}
