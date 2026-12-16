// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "XCPreviewAgentMenu",
  platforms: [
    .macOS(.v14),
    .iOS(.v17),
    .tvOS(.v17),
    .watchOS(.v10),
    .visionOS(.v1),
  ],
  products: [
    .library(name: "XCPreviewAgentMenu", targets: ["XCPreviewAgentMenu"])
  ],
  targets: [
    .target(
      name: "_XCPreviewAgentMenuObjC",
      cSettings: [
        .define("XCPREVIEW_AGENT_MENU_DEBUG", to: "1", .when(configuration: .debug))
      ]
    ),
    .target(
      name: "XCPreviewAgentMenu",
      dependencies: [
        .target(name: "_XCPreviewAgentMenuObjC")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency")
      ]
    ),
    .testTarget(
      name: "XCPreviewAgentMenuTests",
      dependencies: [
        "XCPreviewAgentMenu"
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency")
      ]
    ),
  ]
)
