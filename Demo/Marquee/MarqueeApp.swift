import HandySwiftUI
import SwiftUI

@main
struct MarqueeApp: App {
   var body: some Scene {
      WindowGroup {
         RootView()
            #if os(macOS)
               .frame(minWidth: 1280, minHeight: 800)
            #endif
      }
      #if os(macOS)
         .defaultSize(width: 1280, height: 800)
         .defaultPosition(.topLeading)
         .restorationBehavior(.disabled)
         .windowResizability(.contentMinSize)
      #elseif os(visionOS)
         .defaultSize(width: 1280, height: 760)
      #endif
   }
}

/// Settings that screenshots and comparisons pass in as launch arguments, for example `-screen detail -appearance dark`.
///
/// `-showsTokenOverlay YES` turns the overlay on through the same user default the in-app toggle uses.
enum LaunchOptions {
   static func value(_ name: String) -> String? {
      let arguments = ProcessInfo.processInfo.arguments
      guard let index = arguments.firstIndex(of: "-\(name)"), arguments.indices.contains(index + 1) else { return nil }
      return arguments[index + 1]
   }

   /// The title whose detail screen opens at launch: the film for `detail`, the series for `series`.
   static var openedTitle: CatalogTitle? {
      switch self.value("screen") {
      case "detail": Catalog.detailShowcase
      case "series": Catalog.seriesShowcase
      default: nil
      }
   }

   static var colorScheme: ColorScheme? {
      switch self.value("appearance") {
      case "dark": .dark
      case "light": .light
      default: nil
      }
   }

   static var isTakingScreenshots: Bool { self.value("screen") != nil }
}

/// The app's navigation in the idiom of each platform: tabs on iOS, tvOS and visionOS, a sidebar on macOS.
struct RootView: View {
   enum Section: String, CaseIterable, Identifiable {
      case home = "Home"
      case search = "Search"
      case library = "My List"
      case settings = "Settings"

      var id: Self { self }

      var systemImage: String {
         switch self {
         case .home: "house"
         case .search: "magnifyingglass"
         case .library: "rectangle.stack"
         case .settings: "gearshape"
         }
      }
   }

   @AppStorage("showsTokenOverlay") private var showsTokenOverlay = false
   @State private var section: Section? = .home
   @State private var path: [CatalogTitle] = LaunchOptions.openedTitle.map { [$0] } ?? []

   var body: some View {
      self.navigation
         .environment(\.showsTokenOverlay, self.showsTokenOverlay)
         // Spacing and corner radii stay fixed, so the app supports the regular text sizes, not the accessibility sizes.
         .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
         .preferredColorScheme(LaunchOptions.colorScheme)
         #if os(iOS)
            .statusBarHidden(LaunchOptions.isTakingScreenshots)
         #endif
   }

   @ViewBuilder
   private var navigation: some View {
      #if os(macOS)
         NavigationSplitView {
            List(Section.allCases, selection: self.$section) { section in
               Label(section.rawValue, systemImage: section.systemImage)
            }
            .navigationSplitViewColumnWidth(200)
         } detail: {
            self.content(for: self.section ?? .home)
         }
      #else
         TabView {
            ForEach(Section.allCases) { section in
               Tab(section.rawValue, systemImage: section.systemImage) {
                  self.content(for: section)
               }
            }
         }
      #endif
   }

   @ViewBuilder
   private func content(for section: Section) -> some View {
      switch section {
      case .home:
         NavigationStack(path: self.$path) {
            HomeView()
               .navigationDestination(for: CatalogTitle.self) { DetailView(title: $0) }
               #if os(macOS)
                  .navigationTitle("Home")
               #endif
         }
      case .settings:
         SettingsView()
      default:
         ContentUnavailableView(section.rawValue, systemImage: section.systemImage, description: Text("Not part of this demo."))
      }
   }
}

/// The debug settings: the token overlay toggle.
struct SettingsView: View {
   @AppStorage("showsTokenOverlay") private var showsTokenOverlay = false

   var body: some View {
      Form {
         Toggle("Show Token Overlay", isOn: self.$showsTokenOverlay)
      }
   }
}
