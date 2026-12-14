# Preparing for 2.0

Learn how to prepare your code for the upcoming 2.0 release of CasePaths.

## Overview

CasePaths 2.0 will include a small number of breaking changes. To ease the transition, the 1.x
series of the library ships package traits that let you opt into these changes early, one at a
time, and migrate at your own pace.

  * [Enabling traits](#Enabling-traits)
  * [CasePaths2Deprecations](#CasePaths2Deprecations)
  * [ThrowingModify](#ThrowingModify)

## Enabling traits

In a package, enable traits on your dependency on CasePaths in your `Package.swift`:

```swift
dependencies: [
  .package(
    url: "https://github.com/pointfreeco/swift-case-paths",
    from: "1.0.0",
    traits: [
      "CasePaths2Deprecations",
      "ThrowingModify",
    ]
  ),
]
```

In an Xcode project, enable traits from the "Package Dependencies" tab of your project's settings
by selecting CasePaths and checking the traits you want to enable.

## CasePaths2Deprecations

APIs that will change or be removed in 2.0 are soft-deprecated in 1.x. Enable the
`CasePaths2Deprecations` trait to turn these soft deprecations into compiler warnings, which will
help you find code that needs to be updated.

## ThrowingModify

In 2.0, ``CasePathable/modify(_:yield:fileID:filePath:line:column:)`` will throw an error when the enum's case does not match
the given case key path, rather than reporting an issue and leaving the value unchanged. Enable the
`ThrowingModify` trait to adopt this behavior today:

```diff
-result.modify(\.success) { $0 += 1 }
+try result.modify(\.success) { $0 += 1 }
```
