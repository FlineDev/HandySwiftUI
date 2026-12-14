import SnapshotTesting
import SwiftUI
import Testing

@testable import HandySwiftUI

/// Renders the design token previews into reference images, one set per platform the tests run on.
/// Missing references are recorded on the first run.
@MainActor
@Suite(.snapshots(record: .missing))
struct DesignTokenSnapshotTests {
   @Test
   func spacingAllPlatformsLightAndDark() {
      self.assertImage(of: DesignTokenLightAndDark { SpacingTokensPreview(platforms: Platform.designTokenPlatforms) })
   }

   @Test
   func spacingAllPlatformsAccessibilityTextSize() {
      self.assertImage(
         of: DesignTokenLightAndDark([.light]) { SpacingTokensPreview(platforms: Platform.designTokenPlatforms) }
            .environment(\.dynamicTypeSize, .accessibility5)
      )
   }

   @Test
   func cornerRadiusAllPlatformsLightAndDark() {
      self.assertImage(of: DesignTokenLightAndDark { CornerRadiusTokensPreview(platforms: Platform.designTokenPlatforms) })
   }

   @Test
   func cornerRadiusAllPlatformsAccessibilityTextSize() {
      self.assertImage(
         of: DesignTokenLightAndDark([.light]) { CornerRadiusTokensPreview(platforms: Platform.designTokenPlatforms) }
            .environment(\.dynamicTypeSize, .accessibility5)
      )
   }

   @Test
   func opacityStandardAndIncreasedContrastLightAndDark() {
      self.assertImage(of: DesignTokenLightAndDark { OpacityTokensPreview() })
   }

   @Test
   func fontSizesLightAndDark() {
      self.assertImage(of: DesignTokenLightAndDark { FontSizeTokensPreview() })
   }

   // macOS text styles have fixed sizes, so Dynamic Type only changes the fonts on the other platforms
   #if !os(macOS)
      @Test
      func fontSizesAccessibilityTextSize() {
         self.assertImage(of: DesignTokenLightAndDark([.light]) { FontSizeTokensPreview() }.environment(\.dynamicTypeSize, .accessibility3))
      }
   #endif

   private func assertImage(
      of view: some View,
      fileID: StaticString = #fileID,
      file filePath: StaticString = #filePath,
      testName: String = #function,
      line: UInt = #line,
      column: UInt = #column
   ) {
      let renderer = ImageRenderer(content: view.tint(.blue).environment(\.locale, Locale(identifier: "en_US")))
      renderer.scale = 1
      guard let cgImage = renderer.cgImage else {
         Issue.record("Rendering the view failed")
         return
      }

      assertSnapshot(
         of: cgImage,
         as: .image,
         named: Platform.designTokenPlatform.designTokenName,
         fileID: fileID,
         file: filePath,
         testName: testName,
         line: line,
         column: column
      )
   }
}

extension Snapshotting where Value == CGImage, Format == PlatformImage {
   /// Compares a rendered image through SnapshotTesting's image strategy of the platform, which has no `CGImage` strategy itself.
   fileprivate static var image: Self {
      #if os(macOS)
         Snapshotting<NSImage, NSImage>.image(precision: 1, perceptualPrecision: 0.98)
            .pullback { NSImage(cgImage: $0, size: NSSize(width: $0.width, height: $0.height)) }
      #else
         Snapshotting<UIImage, UIImage>.image(precision: 1, perceptualPrecision: 0.98).pullback { UIImage(cgImage: $0) }
      #endif
   }
}

#if os(macOS)
   fileprivate typealias PlatformImage = NSImage
#else
   fileprivate typealias PlatformImage = UIImage
#endif
