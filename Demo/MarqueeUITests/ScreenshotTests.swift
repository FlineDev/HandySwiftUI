import SwiftUI
import UniformTypeIdentifiers
import XCTest

/// Takes real screenshots of the demo app on the platform the tests run on and checks them against reference composites.
///
/// Each composite shows a screen in normal mode next to (portrait) or above (landscape) the same screen with the token overlay.
/// Set `TEST_RUNNER_MARQUEE_EXPORT_DIR` to also write large composites to that folder.
@MainActor
final class ScreenshotTests: XCTestCase {
   override func setUp() {
      self.continueAfterFailure = false
   }

   func testHomeLight() throws { try self.verify(screen: "home", appearance: "light") }
   func testHomeDark() throws { try self.verify(screen: "home", appearance: "dark") }
   func testDetailLight() throws { try self.verify(screen: "detail", appearance: "light") }
   func testDetailDark() throws { try self.verify(screen: "detail", appearance: "dark") }

   private func verify(screen: String, appearance: String) throws {
      let normal = try Screenshotter.capture(screen: screen, appearance: appearance, overlay: false)
      let overlay = try Screenshotter.capture(screen: screen, appearance: appearance, overlay: true)
      let title = "\(Screenshotter.platformName) · \(screen.capitalized) · \(appearance.capitalized)"
      let composite = PairComposite(title: title, normal: normal, overlay: overlay)

      let name = "\(Screenshotter.platformName)-\(screen.capitalized)-\(appearance.capitalized)"
      try Screenshotter.export(composite, name: name)

      let reference = try XCTUnwrap(composite.render(width: PairComposite.referenceWidth))
      try ReferenceImage.verify(reference, named: name)
   }
}

/// Screenshots of the token variants for comparing formulas. Runs only with `TEST_RUNNER_MARQUEE_VARIANTS=1`.
@MainActor
final class VariantScreenshotTests: XCTestCase {
   override func setUpWithError() throws {
      self.continueAfterFailure = false
      try XCTSkipUnless(ProcessInfo.processInfo.environment["MARQUEE_VARIANTS"] == "1", "Variant screenshots run on request only.")
   }

   func testContrastVariants() throws {
      let ids = ["contrast-standard", "contrast-current", "contrast-power", "contrast-step", "contrast-mild"]
      for id in ids {
         for screen in ["home", "detail"] {
            let shot = try Screenshotter.capture(screen: screen, appearance: "light", overlay: false, extra: ["-tuning", id])
            try Screenshotter.export(LabeledShot(label: "Increase Contrast · \(id)", image: shot), name: "Variant-\(id)-\(screen)")
         }
      }
   }

   func testTextSizeVariants() throws {
      let large = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
      let runs: [(id: String, extra: [String])] = [
         ("size-reference", ["-tuning", "size-current"]),
         ("size-none", ["-tuning", "size-none"] + large),
         ("size-current", ["-tuning", "size-current"] + large),
         ("size-strong", ["-tuning", "size-strong"] + large),
         ("size-early", ["-tuning", "size-early"] + large),
      ]
      for run in runs {
         for screen in ["home", "detail"] {
            let shot = try Screenshotter.capture(screen: screen, appearance: "light", overlay: false, extra: run.extra)
            try Screenshotter.export(LabeledShot(label: "Text size · \(run.id)", image: shot), name: "Variant-\(run.id)-\(screen)")
         }
      }
   }
}

#if os(macOS)
   typealias PlatformImage = NSImage

   extension Image {
      init(platformImage: NSImage) { self.init(nsImage: platformImage) }
   }
#else
   typealias PlatformImage = UIImage

   extension Image {
      init(platformImage: UIImage) { self.init(uiImage: platformImage) }
   }
#endif

enum Screenshotter {
   static var platformName: String {
      #if os(macOS)
         "macOS"
      #elseif os(tvOS)
         "tvOS"
      #elseif os(visionOS)
         "visionOS"
      #else
         "iOS"
      #endif
   }

   static var isLandscape: Bool {
      #if os(iOS)
         false
      #else
         true
      #endif
   }

   /// Launches the app with the given settings and returns a screenshot once two consecutive captures match.
   @MainActor
   static func capture(screen: String, appearance: String, overlay: Bool, extra: [String] = []) throws -> PlatformImage {
      let app = XCUIApplication()
      app.launchArguments = ["-screen", screen, "-appearance", appearance, "-showsTokenOverlay", overlay ? "YES" : "NO"] + extra
      app.launch()
      defer { app.terminate() }

      guard app.wait(for: .runningForeground, timeout: 30) else { throw CaptureError.notRunning }
      let marker = app.staticTexts[screen == "detail" ? "Cast" : "Trending Now"]
      guard marker.waitForExistence(timeout: 30) else { throw CaptureError.notRunning }
      var previous: Data?
      let deadline = Date.now.addingTimeInterval(20)
      while Date.now < deadline {
         RunLoop.current.run(until: Date.now.addingTimeInterval(0.75))
         let shot = self.screenshot(of: app)
         let data = shot.pngRepresentation
         if data == previous { return shot.image }
         previous = data
      }
      throw CaptureError.neverSettled
   }

   @MainActor
   private static func screenshot(of app: XCUIApplication) -> XCUIScreenshot {
      #if os(macOS)
         app.windows.firstMatch.screenshot()
      #elseif os(visionOS)
         // The screen of the visionOS simulator captures black, so this captures the largest window: the app window with its ornaments.
         app.windows.allElementsBoundByIndex.max { $0.frame.width < $1.frame.width }!.screenshot()
      #else
         XCUIScreen.main.screenshot()
      #endif
   }

   /// Writes a large rendering of the view to `MARQUEE_EXPORT_DIR` and attaches it to the test result.
   @MainActor
   static func export(_ view: some ExportableComposite, name: String) throws {
      guard let image = view.render(width: view.exportWidth) else { throw CaptureError.renderFailed }
      let png = try XCTUnwrap(image.pngData())
      let attachment = XCTAttachment(data: png, uniformTypeIdentifier: UTType.png.identifier)
      attachment.name = name
      attachment.lifetime = .keepAlways
      XCTContext.runActivity(named: name) { $0.add(attachment) }

      // The macOS test runner is sandboxed; there the attachment in the test result is the export.
      #if !os(macOS)
         guard let folder = ProcessInfo.processInfo.environment["MARQUEE_EXPORT_DIR"] else { return }
         try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
         try png.write(to: URL(filePath: folder).appending(path: "\(name).png"))
      #endif
   }

   enum CaptureError: Error {
      case notRunning, neverSettled, renderFailed
   }
}

#if os(macOS)
   extension NSImage {
      func pngData() -> Data? {
         guard let cgImage = self.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
         return NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:])
      }
   }
#endif

/// A view that renders into an image for the test result and the export folder.
@MainActor
protocol ExportableComposite: View {
   var exportWidth: CGFloat { get }
}

extension ExportableComposite {
   /// Renders the view at the given width in pixels.
   @MainActor
   func render(width: CGFloat) -> PlatformImage? {
      let renderer = ImageRenderer(content: self.frame(width: width).fixedSize(horizontal: false, vertical: true))
      renderer.scale = 1
      #if os(macOS)
         return renderer.nsImage
      #else
         return renderer.uiImage
      #endif
   }
}

/// One screen in normal mode and with the token overlay: side by side for portrait screens, stacked for landscape screens.
struct PairComposite: ExportableComposite {
   /// The width of the stored reference images. Small on purpose: the repository holds them, the export folder holds the large ones.
   static var referenceWidth: CGFloat { Screenshotter.isLandscape ? 450 : 350 }

   let title: String
   let normal: PlatformImage
   let overlay: PlatformImage

   var exportWidth: CGFloat { Screenshotter.isLandscape ? 2400 : 2000 }

   var body: some View {
      VStack(spacing: 12) {
         Text(verbatim: self.title).font(.system(size: 22, weight: .bold))
         if Screenshotter.isLandscape {
            VStack(spacing: 12) { self.panels }
         } else {
            HStack(alignment: .top, spacing: 12) { self.panels }
         }
      }
      .padding(16)
      .foregroundStyle(.black)
      .background(Color(white: 0.93))
   }

   @ViewBuilder
   private var panels: some View {
      Panel(caption: "Normal", image: self.normal)
      Panel(caption: "Token overlay", image: self.overlay)
   }

   private struct Panel: View {
      let caption: String
      let image: PlatformImage

      var body: some View {
         VStack(spacing: 6) {
            Image(platformImage: self.image).resizable().aspectRatio(contentMode: .fit)
            Text(verbatim: self.caption).font(.system(size: 16, weight: .semibold))
         }
      }
   }
}

/// One screenshot with a label above, for the variant comparisons.
struct LabeledShot: ExportableComposite {
   let label: String
   let image: PlatformImage

   var exportWidth: CGFloat { 900 }

   var body: some View {
      VStack(spacing: 10) {
         Text(verbatim: self.label).font(.system(size: 24, weight: .bold))
         Image(platformImage: self.image).resizable().aspectRatio(contentMode: .fit)
      }
      .padding(16)
      .foregroundStyle(.black)
      .background(Color.white)
   }
}
