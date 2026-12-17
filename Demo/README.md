# Marquee

Marquee is a sample media browser for iOS, macOS, tvOS and visionOS that uses only HandySwiftUI's design tokens for its layout. Open `Marquee.xcodeproj` and run the `Marquee` scheme.

- The token overlay is a toggle in the app's settings. Launching with `-showsTokenOverlay YES` turns it on too.
- `-screen detail|series` and `-appearance dark|light` open a given screen and appearance.
- The project uses the JSON project format of Xcode 27.2 and later. `xcrun xcodeproj` edits it from the command line.

## Local checks

These checks run locally only. CI builds the package and runs its unit tests.

### Screenshot tests

`MarqueeUITests` takes screenshots of Home, a film and a series in light and dark mode and compares them with the PNGs in `MarqueeUITests/References`. Run them from the repository root, one platform at a time:

```sh
xcodebuild test -project Demo/Marquee.xcodeproj -scheme Marquee -parallel-testing-enabled NO \
   -destination 'platform=iOS Simulator,name=iPhone 18 Pro'

xcodebuild test -project Demo/Marquee.xcodeproj -scheme Marquee -parallel-testing-enabled NO \
   -destination 'platform=tvOS Simulator,name=Apple TV 4K (4th generation)'

xcodebuild test -project Demo/Marquee.xcodeproj -scheme Marquee -parallel-testing-enabled NO \
   -destination 'platform=visionOS Simulator,name=Apple Vision Pro'

xcodebuild test -project Demo/Marquee.xcodeproj -scheme Marquee -parallel-testing-enabled NO \
   -destination 'platform=macOS'
```

The references were taken on these devices; other devices render slightly differently. A missing reference is written to `References` and the test fails once, so look at the new image before running the test again. To update a reference, delete it and run the test twice. The macOS test runner is sandboxed: there the new image is attached to the test result instead.

### Increase Contrast and text size

These settings cannot be set from a UI test, so check them by hand on an iPhone simulator that has Marquee installed, for example after the screenshot tests ran on it. Turn on Increase Contrast and open the film screen in dark mode:

```sh
xcrun simctl boot 'iPhone 18 Pro'
xcrun simctl ui 'iPhone 18 Pro' increase_contrast enabled
xcrun simctl launch --terminate-running-process 'iPhone 18 Pro' dev.fline.handyswiftui.Marquee -screen detail -appearance dark
```

Compare the Play label, the Trailer background and the cast chips with the same screen after `xcrun simctl ui 'iPhone 18 Pro' increase_contrast disabled` and a new launch.

For the largest supported text size, launch with:

```sh
xcrun simctl launch --terminate-running-process 'iPhone 18 Pro' dev.fline.handyswiftui.Marquee -screen detail -UIPreferredContentSizeCategoryName UICTContentSizeCategoryXXXL
```

The text grows, while spacings and corner radii stay the same. The app caps the text size at `.xxxLarge`.
