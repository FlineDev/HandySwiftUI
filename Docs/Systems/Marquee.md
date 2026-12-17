# Marquee demo

Checked against `253e4bd` on 2026-12-15. The screenshot tests open the featured catalog, a film, and a series in both appearances, with and without the token overlay.

## Behaviour

| Situation | What appears | Verification |
|---|---|---|
| Home opens | Featured artwork starts at the top edge of the content area. On Apple TV, the artwork extends beyond the horizontal safe area while controls and shelves start at that safe area. | `testHomeLight`, `testHomeDark` |
| Home or a detail screen opens on iPhone or Mac | The artwork extends behind the iPhone status bar. On Mac, the toolbar hides the window title and keeps the back button on detail screens. | `testHomeLight`, `testHomeDark`, `testSeriesLight`, `testSeriesDark` |
| A poster is shown | Its age rating is readable in the upper-right corner of the artwork. | `testHomeLight`, `testHomeDark` |
| Film or series detail opens | With at least 800 points of usable width, the title appears on the left and the synopsis and actions appear on the right, over the artwork. At narrower widths, actions and synopsis appear below the artwork. | `testDetailLight`, `testDetailDark`, `testSeriesLight`, `testSeriesDark` |
| A cast member or episode is shown | The cast capsule has equal insets around the monogram at its rounded end. A clock badge distinguishes episode length from the synopsis. | `testDetailLight`, `testDetailDark`, `testSeriesLight`, `testSeriesDark` |
| Use the Apple TV remote in a series detail | Left and right move between Play and Trailer. Down reaches the seasons, and Up returns to the actions. | `testSeriesActionsConnectToSeasons` |
| Trailer gains focus on Apple TV | The label turns black over the light focus highlight. | Inspect the `tvOS-Focus-Trailer` attachment from `testSeriesActionsConnectToSeasons`. The test checks focus, not color. |

## Layout

```mermaid
flowchart TD
    Detail[Open a title] --> Width{Usable width at least 800 pt?}
    Width -->|Yes| Columns[Title left, synopsis and actions right]
    Width -->|No| Stack[Title above synopsis and actions]
    Columns --> Below[Episodes if available, cast, related titles]
    Stack --> Below
```

## Anchors

- `Demo/Marquee/MarqueeApp.swift:MarqueeApp`
- `Demo/Marquee/Views/HomeView.swift:ArtworkScrollView`
- `Demo/Marquee/Views/HomeView.swift:PosterCard`
- `Demo/Marquee/Views/DetailView.swift:DetailView`
- `Demo/Marquee/Views/DetailView.swift:CastChip`
- `Demo/Marquee/Views/EpisodeList.swift:EpisodeRow`
- `Demo/MarqueeUITests/ScreenshotTests.swift:ScreenshotTests`
