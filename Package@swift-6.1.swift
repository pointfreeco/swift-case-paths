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
      name: "CasePathsCore",
      targets: ["CasePathsCore"]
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
    .package(url: "https://github.com/pointfreeco/xctest-dynamic-overlay", from: "1.13.0"),
    .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
  ],
  targets: [
    .target(
      name: "CasePaths",
      dependencies: [
        "CasePathsCore",
        "CasePathsMacros",
      ]
    ),
    .target(
      name: "CasePathsCore",
      dependencies: [
        .product(name: "IssueReporting", package: "xctest-dynamic-overlay")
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
    .package(url: "https://github.com/pointfreeco/swift-macro-testing", from: "0.2.0")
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
