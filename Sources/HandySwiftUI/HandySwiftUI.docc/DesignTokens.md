# Design Tokens

Replace magic numbers with a small set of named steps for spacing, corner radii, opacity and font sizes.

## Overview

A design token is a named value for a visual decision: how much space sits between two views, how round a card is, how strongly a background is tinted. HandySwiftUI ships four sets of tokens:

| Token | Steps | Used for |
|-------|-------|----------|
| ``Spacing`` | `xxSmall` … `xxLarge` | paddings, stack spacings, gaps |
| ``CornerRadius`` | `xSmall` … `xLarge` | cards, buttons, images, badges |
| ``Opacity`` | `xxLight` … `xxStrong` | tinted backgrounds, dividers, overlays, scrims |
| ``SwiftUICore/Font/Size`` | `xxSmall` … `xxLarge` | text sizes, backed by Dynamic Type text styles |

### Why magic numbers hurt

A literal like `.padding(14)` answers "how much space here?" once, in one place. A typical app ends up with dozens of these answers: 12 in one card, 14 in the next, 15 where someone nudged a value until it looked right. Each number is reasonable on its own, but together they make a screen feel slightly uneven, and changing the look later means finding and editing every one of them.

The same literal also has no meaning on another platform. 14 points of padding feel right on iPhone, cramped on Apple TV, where users sit meters away, and loose on a Mac, where controls are denser.

### Why it matters even more with AI

Coding assistants write a lot of SwiftUI today, and they love literals. Asked for a card, a model writes `.padding(16)` in one file and `.padding(12)` in the next, depending on what it saw last. It cannot know your app's spacing rules unless they are written down in the code.

Tokens are that written-down rule. When a project uses `Spacing.medium` everywhere, both people and assistants copy the pattern, the choices stay limited to a handful of steps, and a review can spot a stray literal at a glance. A short instruction such as "use `Spacing`, `CornerRadius`, `Opacity` and `.font(_:weight:design:)` instead of numbers" is enough to keep generated code consistent with the rest of the app.

### Size names, not semantic names

The tokens are named by size (`small`, `medium`, `large`) and not by purpose (`cardPadding`, `buttonRadius`). Size names form a fixed, ordered scale that every app can share: you always know that `large` is more than `medium`, and there are only a few steps to pick from. Purpose names depend on the app, keep growing, and often end up with different names for the same value.

Each step still carries a meaning per platform, because its value adapts to where the app runs. `Spacing.medium` is 16 points on iOS, 14 on macOS, 32 on tvOS, 20 on visionOS and 8 on watchOS. So "medium spacing" means "the usual space between related groups", and each platform gets the value that feels right there. You write the layout once and it fits iPhone, Mac, Apple TV and Vision Pro.

![The summary card from the examples below, rendered on iOS, macOS, tvOS and visionOS. The same code gets a larger padding, corner radius and text on Apple TV and a denser layout on the Mac.](DesignTokensPlatforms)

When your app needs purpose names, build them on top of the steps, so they inherit the per-platform values:

```swift
extension Spacing {
   static var cardPadding: CGFloat { Spacing.medium }
}

extension CornerRadius {
   static var card: CGFloat { CornerRadius.large }
}

extension Font {
   static let cardTitle: Font = .sized(.large, weight: .semibold)
}
```

### Picking a step

- **Spacing:** `xxSmall` and `xSmall` between a title and its subtitle or an icon and its label, `small` and `medium` inside cards and between related groups, `large` and above between sections and around screen content.
- **Corner radius:** `xSmall` for badges and small thumbnails, `small` and `medium` for buttons and list images, `large` and `xLarge` for cards and sheets. Use `Capsule()` for fully rounded ends.
- **Opacity:** `xxLight` to `light` for tinted backgrounds, `medium` for borders, dividers and disabled content, `strong` for dimming overlays, `xStrong` and `xxStrong` for scrims that keep text readable on top of images.
- **Font size:** `medium` for body text, `small` and below for secondary details, `large` and above for titles.

Spacings and corner radii stay the same at every text size: support the regular sizes up to `.xxxLarge` and change the layout rather than the values beyond that. Opacity levels can follow the user's Increase Contrast setting through ``SwiftUICore/View/adaptiveOpacity(_:)`` or ``Opacity/adjusted(_:for:)``.

## Examples

### A summary card

```swift
VStack(alignment: .leading, spacing: Spacing.xxSmall) {
   Text("Weekly Summary")
      .font(.large, weight: .semibold)
   Text("12 tasks done")
      .font(.small)
      .foregroundStyle(.secondary)
}
.frame(maxWidth: .infinity, alignment: .leading)
.padding(Spacing.medium)
.background(.tint.opacity(Opacity.xLight), in: .rect(cornerRadius: CornerRadius.large))
```

![A light blue card with the title Weekly Summary and the subtitle 12 tasks done.](DesignTokensSummaryCard)

### A list row with a thumbnail

```swift
HStack(spacing: Spacing.small) {
   Image(episode.still)
      .resizable()
      .aspectRatio(16 / 9, contentMode: .fill)
      .frame(width: 96)
      .clipShape(.rect(cornerRadius: CornerRadius.small))

   VStack(alignment: .leading, spacing: Spacing.xxSmall) {
      Text(episode.title)
         .font(.medium, weight: .semibold)
      Text(episode.duration)
         .font(.xSmall)
         .foregroundStyle(.secondary)
   }
}
.padding(.vertical, Spacing.xSmall)
```

![Two episode rows, each with a rounded still image, a bold title and a smaller gray duration.](DesignTokensListRow)

### A selectable chip

```swift
Text(genre.name)
   .font(.small, weight: .medium)
   .padding(.horizontal, Spacing.small)
   .padding(.vertical, Spacing.xxSmall)
   .background(.tint.opacity(isSelected ? Opacity.light : Opacity.xxLight), in: .capsule)
```

![Three genre chips. The selected chip Drama has a stronger tint than Comedy and Sci-Fi.](DesignTokensChips)

### Text on top of an image

```swift
Image(movie.backdrop)
   .resizable()
   .aspectRatio(contentMode: .fill)
   .overlay(alignment: .bottomLeading) {
      Text(movie.title)
         .font(.xLarge, weight: .bold)
         .foregroundStyle(.white)
         .padding(Spacing.large)
         .frame(maxWidth: .infinity, alignment: .leading)
         .background(
            LinearGradient(colors: [.clear, .black.opacity(Opacity.xStrong)], startPoint: .top, endPoint: .bottom)
         )
   }
   .clipShape(.rect(cornerRadius: CornerRadius.xLarge))
```

![A rounded backdrop image with the title Neon Tide in white on a dark gradient at the bottom.](DesignTokensTextOnImage)

### A dimmed background and a divider

```swift
ZStack {
   Color.black
      .adaptiveOpacity(Opacity.strong)
      .ignoresSafeArea()

   VStack(spacing: Spacing.medium) {
      Text("Delete this list?")
         .font(.large, weight: .semibold)
      Divider()
         .adaptiveOpacity(Opacity.medium)
      HStack(spacing: Spacing.small) {
         Button("Cancel", role: .cancel) {}
         Button("Delete", role: .destructive) {}
      }
   }
   .padding(Spacing.large)
   .background(.regularMaterial, in: .rect(cornerRadius: CornerRadius.xLarge))
   .padding(Spacing.xLarge)
}
```

![A confirmation dialog on a rounded material background over a dimmed list, with a divider between the question and the Cancel and Delete buttons.](DesignTokensDimmedDialog)

The `Demo` folder of the repository contains Marquee, a media browser for iOS, macOS, tvOS and visionOS that uses only these tokens for its layout. Its token overlay marks where each token is used on screen, which makes the per-platform values easy to compare.

## Topics

### Tokens

- ``Spacing``
- ``CornerRadius``
- ``Opacity``
- ``SwiftUICore/Font/Size``

### Applying Tokens

- ``SwiftUICore/View/font(_:weight:design:)``
- ``SwiftUICore/Font/sized(_:weight:design:)``
- ``SwiftUICore/View/adaptiveOpacity(_:)``
