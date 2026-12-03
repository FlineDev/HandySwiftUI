<img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/HandySwiftUI.png" width="256" />

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FFlineDev%2FHandySwiftUI%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/FlineDev/HandySwiftUI)

# HandySwiftUI

The goal of this library is to **provide handy UI features** that didn't make it into the SwiftUI (yet).

Checkout [HandySwift](https://github.com/FlineDev/HandySwift) for handy Swift features that should have been part of the Swift standard library in the first place.


## Documentation

Learn how you can make the most of HandySwiftUI by reading the guides inside the documentation:

[📖 Open HandySwiftUI Documentation](https://swiftpackageindex.com/FlineDev/HandySwiftUI/documentation/handyswiftui)

<a href="https://swiftpackageindex.com/FlineDev/HandySwiftUI/documentation/handyswiftui">
  <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Docs.jpeg" />
</a>


## Migrating to 3.0.0

`SFSymbol`, `Emoji`, `SearchableGridPicker` and `SearchableOption` move from HandySwiftUI to [Symbolingo](https://github.com/FlineDev/Symbolingo). Add Symbolingo only to targets that use these APIs. HandySwiftUI does not depend on or re-export Symbolingo.

### Swift Package Manager

Keep the HandySwiftUI dependency for other HandySwiftUI APIs. Add Symbolingo to your package dependencies:

```swift
.package(url: "https://github.com/FlineDev/Symbolingo.git", from: "1.0.0")
```

Add its product to each target that uses the moved APIs:

```swift
.product(name: "Symbolingo", package: "Symbolingo")
```

In Xcode, add the same repository under Package Dependencies and link the Symbolingo product to the appropriate targets.

### Imports and type references

Add `import Symbolingo` in files using the moved APIs. Keep `import HandySwiftUI` where the file still uses other HandySwiftUI APIs. Replace it otherwise.

```swift
import SwiftUI
import Symbolingo

struct SettingsView: View {
   @State private var selection: SFSymbol?

   var body: some View {
      NavigationStack {
         Form {
            SearchableGridPicker(
               title: "Choose Symbol",
               options: SFSymbol.allCases,
               selection: $selection
            )
         }
      }
   }
}
```

Replace module-qualified references such as `HandySwiftUI.SFSymbol` with `Symbolingo.SFSymbol`. The same applies to `Emoji`, `SearchableGridPicker` and `SearchableOption`.

Custom `SearchableOption` conformances keep their `id`, `view` and `searchTerms` requirements. Symbolingo also supports `searchTerms(for:)` for locale-specific keywords; its default implementation uses `searchTerms`.

Symbolingo requires Swift 6.4 and supports iOS 18, macOS 15, tvOS 18, visionOS 2 and watchOS 11 or later.


## Showcase

I created this library for my own Indie apps (download & rate them to show your appreciation):

<table>
  <tr>
    <th>App Icon</th>
    <th>App Name & Description</th>
    <th>Supported Platforms</th>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6476773066?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/TranslateKit.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6476773066?pt=549314&ct=github.com&mt=8">
        <strong>TranslateKit: App Localization</strong>
      </a>
      <br />
      AI-powered app localization with unmatched accuracy. Fast & easy: AI & proofreading, 125+ languages, market insights. Budget-friendly, free to try.
    </td>
    <td>Mac</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6502914189?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/FreemiumKit.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6502914189?pt=549314&ct=github.com&mt=8">
        <strong>FreemiumKit: In-App Purchases for Indies</strong>
      </a>
      <br />
      Simple In-App Purchases and Subscriptions: Automation, Paywalls, A/B Testing, Live Notifications, PPP, and more.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6587583340?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/PleydiaOrganizer.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6587583340?pt=549314&ct=github.com&mt=8">
        <strong>Pleydia Organizer: Movie & Series Renamer</strong>
      </a>
      <br />
      Simple, fast, and smart media management for your Movie, TV Show and Anime collection.
    </td>
    <td>Mac</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6480134993?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/FreelanceKit.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6480134993?pt=549314&ct=github.com&mt=8">
        <strong>FreelanceKit: Project Time Tracking</strong>
      </a>
      <br />
      Simple & affordable time tracking with a native experience for all devices. iCloud sync & CSV export included.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6472669260?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/CrossCraft.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6472669260?pt=549314&ct=github.com&mt=8">
        <strong>CrossCraft: Custom Crosswords</strong>
      </a>
      <br />
      Create themed & personalized crosswords. Solve them yourself or share them to challenge others.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6477829138?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/FocusBeats.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6477829138?pt=549314&ct=github.com&mt=8">
        <strong>FocusBeats: Pomodoro + Music</strong>
      </a>
      <br />
      Deep Focus with proven Pomodoro method & select Apple Music playlists & themes. Automatically pauses music during breaks.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6478062053?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/Posters.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6478062053?pt=549314&ct=github.com&mt=8">
        <strong>Posters: Discover Movies at Home</strong>
      </a>
      <br />
      Auto-updating & interactive posters for your home with trailers, showtimes, and links to streaming services.
    </td>
    <td>Vision</td>
  </tr>
</table>
