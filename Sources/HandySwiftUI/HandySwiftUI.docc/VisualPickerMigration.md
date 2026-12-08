# Migrating to HandySwiftUI 3.0.0

HandySwiftUI 3.0.0 requires Swift 6.4 and supports iOS 18, macOS 15, tvOS 18, visionOS 2, and watchOS 11 or later. Keep using HandySwiftUI 2.1.0 if your app supports older OS versions.

## Searchable emoji and SF Symbol pickers

The searchable emoji and SF Symbol picker APIs move to [VisualPicker](https://github.com/FlineDev/VisualPicker).

### Swift Package Manager

Add [VisualPicker 1.0.0](https://github.com/FlineDev/VisualPicker/releases/tag/1.0.0) to your package dependencies.

```swift
.package(url: "https://github.com/FlineDev/VisualPicker.git", from: "1.0.0")
```

Add the product to each target that uses any of the moved APIs or types.

```swift
.product(name: "VisualPicker", package: "visualpicker")
```

In Xcode, add the same repository under Package Dependencies and link the `VisualPicker` product to those targets.

### Imports and type references

Add `import VisualPicker` in files that use the moved APIs. Keep the HandySwiftUI dependency and `import HandySwiftUI` where you use other HandySwiftUI APIs.

| HandySwiftUI 2.x | VisualPicker 1.0.0 |
| --- | --- |
| `SearchableGridPicker` | `VisualPicker` |
| `SearchableOption` | `VisualPickerOption` |
| `Emoji` | `VisualSet.Emoji` |
| `SFSymbol` | `VisualSet.SFSymbol` |

### Built-in catalogs and custom options

Use `.emoji` with a `VisualSet.Emoji?` selection and `.sfSymbols` with a `VisualSet.SFSymbol?` selection. Both presets include the full catalog. Pass an array for a subset or your own options.

```swift
import SwiftUI
import VisualPicker

struct PickerSettings: View {
   @State private var emoji: VisualSet.Emoji?
   @State private var symbol: VisualSet.SFSymbol?
   @State private var accent: VisualSet.SFSymbol?
   @State private var fruit: Fruit?

   var body: some View {
      NavigationStack {
         Form {
            VisualPicker(title: "Emoji", options: .emoji, selection: $emoji)
            VisualPicker(title: "Symbol", options: .sfSymbols, selection: $symbol)
            VisualPicker(title: "Accent", options: [.star, .heart], selection: $accent)
            VisualPicker(title: "Fruit", options: [
               Fruit(id: "🍎", searchTerms: ["apple"]),
               Fruit(id: "🍌", searchTerms: ["banana"]),
            ], selection: $fruit)
         }
      }
   }
}

struct Fruit: VisualPickerOption {
   let id: String
   let searchTerms: [String]
   var view: some View { Text(verbatim: id) }
}
```

Custom options still provide an `id`, a `view`, and `searchTerms` after switching to `VisualPickerOption`. Implement `searchTerms(for:)` to provide locale-specific terms. Its default implementation uses `searchTerms`.

If your app stores a symbol name or emoji string, keep the stored string. Initialize `VisualSet.SFSymbol` or `VisualSet.Emoji` with `init(rawValue:)`, and handle `nil` for values outside the catalog.

## Other source changes

- Replace the removed `ProgressState` type alias with `AsyncState`.
- Keep user-provided picker titles in a `String` value. `HPicker` and `VPicker` now localize string literals and still display `String` values verbatim.
- Use SwiftUI colors in place of deprecated aliases. For example, replace `Color.label` with `Color.primary`, `Color.secondaryLabel` with `Color.secondary`, and `Color.systemBlue` with `Color.blue`.
