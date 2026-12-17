// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "australia-tax-file-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsAustraliaTaxFileNumber", targets: ["PublicProjectsAustraliaTaxFileNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsAustraliaTaxFileNumber", path: "implementations/swift/Sources/PublicProjectsAustraliaTaxFileNumber"),
        .testTarget(name: "PublicProjectsAustraliaTaxFileNumberTests", dependencies: ["PublicProjectsAustraliaTaxFileNumber"], path: "implementations/swift/Tests/PublicProjectsAustraliaTaxFileNumberTests"),
    ]
)
