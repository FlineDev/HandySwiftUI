// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "HandySwiftUI",
   defaultLocalization: "en",
   platforms: [.iOS(.v18), .macOS(.v15), .tvOS(.v18), .visionOS(.v2), .watchOS(.v11)],
   products: [.library(name: "HandySwiftUI", targets: ["HandySwiftUI"])],
   dependencies: [
      .package(url: "https://github.com/FlineDev/HandySwift.git", from: "4.4.0"),
      .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.0"),
   ],
   targets: [
      .target(
         name: "HandySwiftUI",
         dependencies: [.product(name: "HandySwift", package: "HandySwift")],
         resources: [.process("Localizable.xcstrings")]
      ),
      .testTarget(
         name: "HandySwiftUITests",
         dependencies: ["HandySwiftUI", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
         exclude: ["__Snapshots__"]
      ),
   ]
)
