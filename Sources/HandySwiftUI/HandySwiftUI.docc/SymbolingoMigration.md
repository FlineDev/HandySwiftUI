# Migrating to HandySwiftUI 3.0.0

`SFSymbol`, `Emoji`, `SearchableGridPicker` and `SearchableOption` move from HandySwiftUI to [Symbolingo](https://github.com/FlineDev/Symbolingo). Add Symbolingo only to targets that use these APIs. HandySwiftUI does not depend on or re-export Symbolingo.

## Swift Package Manager

Keep the HandySwiftUI dependency for other HandySwiftUI APIs. Add Symbolingo to your package dependencies:

```swift
.package(url: "https://github.com/FlineDev/Symbolingo.git", from: "1.0.0")
```

Add its product to each target that uses the moved APIs:

```swift
.product(name: "Symbolingo", package: "Symbolingo")
```

In Xcode, add the same repository under Package Dependencies and link the Symbolingo product to the appropriate targets.

## Imports and type references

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
