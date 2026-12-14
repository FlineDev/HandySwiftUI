import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest

/// Compares a rendered image with its stored reference PNG in `References/` next to this file.
///
/// A missing reference is written and the test fails once, so a new reference is always looked at before it counts.
/// Screenshots of different machines differ slightly in antialiasing, so pixels may differ by a small amount
/// and a small share of pixels may differ more.
enum ReferenceImage {
   static let channelTolerance = 24
   static let allowedDifferentShare = 0.01

   static func verify(_ image: PlatformImage, named name: String, filePath: StaticString = #filePath) throws {
      let folder = URL(filePath: "\(filePath)").deletingLastPathComponent().appending(path: "References")
      let url = folder.appending(path: "\(name).png")
      let actual = try XCTUnwrap(self.cgImage(of: image))

      guard FileManager.default.fileExists(atPath: url.path()) else {
         do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try self.writePNG(actual, to: url)
            XCTFail("Recorded a new reference image at \(url.path()). Look at it, then run the test again.")
         } catch {
            // The macOS test runner is sandboxed and cannot write into the source folder.
            self.attach(actual, name: name)
            XCTFail("No reference image at \(url.path()). The new image is attached to the test result as \(name).")
         }
         return
      }

      let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
      let expected = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))
      guard actual.width == expected.width, actual.height == expected.height else {
         self.attach(actual, name: "\(name)-actual")
         XCTFail("\(name): size \(actual.width)×\(actual.height) differs from the reference \(expected.width)×\(expected.height).")
         return
      }

      let share = self.differentShare(actual, expected)
      if share > self.allowedDifferentShare {
         self.attach(actual, name: "\(name)-actual")
         XCTFail("\(name): \(String(format: "%.2f", share * 100)) % of the pixels differ from the reference, more than \(self.allowedDifferentShare * 100) %.")
      }
   }

   /// Whether two images have the same size and differ by no more than a reference comparison allows.
   static func matches(_ lhs: PlatformImage, _ rhs: PlatformImage) -> Bool {
      guard let left = self.cgImage(of: lhs), let right = self.cgImage(of: rhs), left.width == right.width, left.height == right.height else {
         return false
      }
      return self.differentShare(left, right) <= self.allowedDifferentShare
   }

   private static func cgImage(of image: PlatformImage) -> CGImage? {
      #if os(macOS)
         image.cgImage(forProposedRect: nil, context: nil, hints: nil)
      #else
         image.cgImage
      #endif
   }

   private static func pixels(of image: CGImage) -> [UInt8] {
      var buffer = [UInt8](repeating: 0, count: image.width * image.height * 4)
      buffer.withUnsafeMutableBytes { bytes in
         let context = CGContext(
            data: bytes.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
         )
         context?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
      }
      return buffer
   }

   private static func differentShare(_ lhs: CGImage, _ rhs: CGImage) -> Double {
      let left = self.pixels(of: lhs)
      let right = self.pixels(of: rhs)
      var different = 0
      for pixel in stride(from: 0, to: left.count, by: 4) {
         for channel in 0..<3 where abs(Int(left[pixel + channel]) - Int(right[pixel + channel])) > self.channelTolerance {
            different += 1
            break
         }
      }
      return Double(different) / Double(left.count / 4)
   }

   private static func writePNG(_ image: CGImage, to url: URL) throws {
      guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
         throw CocoaError(.fileWriteNoPermission, userInfo: [NSFilePathErrorKey: url.path()])
      }
      CGImageDestinationAddImage(destination, image, nil)
      guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path()]) }
   }

   private static func attach(_ image: CGImage, name: String) {
      let data = NSMutableData()
      if let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) {
         CGImageDestinationAddImage(destination, image, nil)
         CGImageDestinationFinalize(destination)
      }
      let attachment = XCTAttachment(data: data as Data, uniformTypeIdentifier: UTType.png.identifier)
      attachment.name = name
      attachment.lifetime = .keepAlways
      XCTContext.runActivity(named: name) { $0.add(attachment) }
   }
}
