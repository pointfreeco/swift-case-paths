// swift-tools-version: 6.1

import CompilerPluginSupport
import Foundation
import PackageDescription

let package = Package(
  name: "swift-case-paths",
  platforms: [
    .iOS(.v13),
    .macOS(.v10_15),
    .tvOS(.v13),
    .watchOS(.v6),
  ],
  products: [
    .library(
      name: "CasePaths",
      targets: ["CasePaths"]
    ),
    .library(
      name: "CasePathsMacrosSupport",
      targets: ["CasePathsMacrosSupport"]
    ),
  ],
  traits: [
    .trait(
      name: "CasePaths2Deprecations",
      description: """
        Hard-deprecates APIs that will be changed or removed in CasePaths 2.0.
        """
    ),
    .trait(
      name: "ThrowingModify",
      description: """
        Makes 'CasePathable.modify' throw an error when the case does not match, which will be the \
        default behavior in CasePaths 2.0.
        """
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
  ],
  targets: [
    .target(
      name: "CasePaths",
      dependencies: [
        "CasePaths1",
        "CasePaths2",
        "CasePathsMacros",
      ]
    ),
    .target(
      name: "CasePathsMacrosSupport",
      dependencies: [
        .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
        .product(name: "SwiftDiagnostics", package: "swift-syntax"),
        .product(name: "SwiftSyntax", package: "swift-syntax"),
        .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
      ]
    ),
    .macro(
      name: "CasePathsMacros",
      dependencies: [
        "CasePathsMacrosSupport",
        .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
        .product(name: "SwiftSyntax", package: "swift-syntax"),
      ]
    ),
    .testTarget(
      name: "CasePathsTests",
      dependencies: [
        "CasePaths",
        "CasePathsMacrosSupport",
      ]
    ),
    .target(
      name: "CasePaths1",
      path: "Sources/VersionMarkerModules/CasePaths1"
    ),
    .target(
      name: "CasePaths2",
      path: "Sources/VersionMarkerModules/CasePaths2"
    ),
  ],
  swiftLanguageModes: [.v6]
)

if ProcessInfo.processInfo.environment["SPI_BUILD"] != nil {
  package.traits.insert(.default(enabledTraits: ["ThrowingModify"]))
}

#if !os(Windows)
  // Add the documentation compiler plugin if possible
  package.dependencies.append(
    .package(url: "https://github.com/apple/swift-docc-plugin", from: "1.0.0")
  )
#endif

if ProcessInfo.processInfo.environment["OMIT_MACRO_TESTS"] == nil {
  package.dependencies.append(
    .package(url: "https://github.com/pointfreeco/swift-macro-testing", from: "0.7.0")
  )
  package.targets.append(
    .testTarget(
      name: "CasePathsMacrosTests",
      dependencies: [
        "CasePathsMacros",
        "CasePathsMacrosSupport",
        .product(
          name: "MacroTesting",
          package: "swift-macro-testing"
        ),
      ]
    )
  )
}

for target in package.targets {
  target.swiftSettings = target.swiftSettings ?? []
  target.swiftSettings?.append(contentsOf: [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("ImmutableWeakCaptures"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
  ])
}
