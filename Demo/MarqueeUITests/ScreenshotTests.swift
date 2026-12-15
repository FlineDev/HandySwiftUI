import SwiftUI
import UniformTypeIdentifiers
import XCTest

/// Takes real screenshots of the demo app on the platform the tests run on and checks them against reference composites.
///
/// Each composite shows a screen in normal mode next to (portrait) or above (landscape) the same screen with the token overlay.
/// Set `TEST_RUNNER_MARQUEE_EXPORT_DIR` to also write large composites to that folder.
/// xcodebuild passes it to the test runner without the `TEST_RUNNER_` prefix, as `MARQUEE_EXPORT_DIR`.
@MainActor
final class ScreenshotTests: XCTestCase {
   override func setUp() {
      self.continueAfterFailure = false
   }

   func testHomeLight() throws { try self.verify(screen: "home", appearance: "light") }
   func testHomeDark() throws { try self.verify(screen: "home", appearance: "dark") }
   func testDetailLight() throws { try self.verify(screen: "detail", appearance: "light") }
   func testDetailDark() throws { try self.verify(screen: "detail", appearance: "dark") }
   func testSeriesLight() throws { try self.verify(screen: "series", appearance: "light") }
   func testSeriesDark() throws { try self.verify(screen: "series", appearance: "dark") }

   #if os(tvOS)
      func testSeriesActionsConnectToSeasons() {
         let app = XCUIApplication()
         app.launchArguments = ["-screen", "series", "-appearance", "dark", "-showsTokenOverlay", "NO"]
         app.launch()
         defer { app.terminate() }

         let play = app.buttons["Play S1 · E1"]
         let trailer = app.buttons["Trailer"]
         let focusedSeason = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ AND hasFocus == YES", "Season ")).firstMatch
         XCTAssertTrue(play.waitForExistence(timeout: 10))

         let remote = XCUIRemote.shared
         if !play.hasFocus {
            remote.press(.down)
         }
         XCTAssertTrue(play.wait(for: \.hasFocus, toEqual: true, timeout: 5))
         self.attachFocusedScreen(named: "tvOS-Focus-Play")
         remote.press(.right)
         XCTAssertTrue(trailer.wait(for: \.hasFocus, toEqual: true, timeout: 5))
         self.attachFocusedScreen(named: "tvOS-Focus-Trailer")
         remote.press(.left)
         XCTAssertTrue(play.wait(for: \.hasFocus, toEqual: true, timeout: 5))
         remote.press(.down)
         XCTAssertTrue(focusedSeason.waitForExistence(timeout: 5))
         remote.press(.up)
         XCTAssertTrue(play.wait(for: \.hasFocus, toEqual: true, timeout: 5))
      }

      private func attachFocusedScreen(named name: String) {
         let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
         attachment.name = name
         attachment.lifetime = .keepAlways
         self.add(attachment)
      }
   #endif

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
   ///
   /// Two captures match with the same tolerance as the reference comparison, so a blinking caret or antialiasing noise does not keep it waiting.
   @MainActor
   static func capture(screen: String, appearance: String, overlay: Bool) throws -> PlatformImage {
      let app = XCUIApplication()
      app.launchArguments = ["-screen", screen, "-appearance", appearance, "-showsTokenOverlay", overlay ? "YES" : "NO"]
      app.launch()
      defer { app.terminate() }

      guard app.wait(for: .runningForeground, timeout: 30) else { throw CaptureError.notRunning }
      let marker = app.staticTexts[["home": "Trending Now", "detail": "Cast", "series": "Episodes"][screen] ?? "Cast"]
      guard marker.waitForExistence(timeout: 30) else { throw CaptureError.notRunning }
      #if os(tvOS)
         // The focus engine places focus a moment after launch, and the focused button grows and lifts.
         let focused = app.descendants(matching: .any).element(matching: NSPredicate(format: "hasFocus == true"))
         guard focused.waitForExistence(timeout: 30) else { throw CaptureError.notRunning }
      #endif
      var previous: PlatformImage?
      let deadline = Date.now.addingTimeInterval(20)
      while Date.now < deadline {
         RunLoop.current.run(until: Date.now.addingTimeInterval(0.75))
         let image = self.screenshot(of: app).image
         if let previous, ReferenceImage.matches(image, previous) { return image }
         previous = image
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
   static func export(_ composite: PairComposite, name: String) throws {
      guard let image = composite.render(width: PairComposite.exportWidth) else { throw CaptureError.renderFailed }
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

/// One screen in normal mode and with the token overlay: side by side for portrait screens, stacked for landscape screens.
struct PairComposite: View {
   /// The width of the stored reference images. Small on purpose: the repository holds them, the export folder holds the large ones.
   static var referenceWidth: CGFloat { Screenshotter.isLandscape ? 450 : 350 }

   /// The width of the large composites in the export folder and the test result.
   static var exportWidth: CGFloat { Screenshotter.isLandscape ? 2400 : 2000 }

   let title: String
   let normal: PlatformImage
   let overlay: PlatformImage

   /// Renders the composite at the given width in pixels.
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
