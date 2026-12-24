# reference

Use this package to hold a class instance without keeping it alive, for example a back-pointer to a parent or delegate: weak, unowned, and unowned across a concurrency boundary.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/reference", branch: "main")`
- `.product(name: "Reference", package: "reference")`
- `.product(name: "Reference Test Support", package: "reference")`

## Products

- `Reference` (library)
- `Reference Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Reference

- `Reference` (enum)
- `Reference.Atomic` (struct)
- `Reference.Unowned` (struct)
- `Reference.Unowned.Sendable` (enum)
- `Reference.Unowned.Sendable.Checked` (struct)
- `Reference.Unowned.Sendable.Unchecked` (struct)
- `Reference.Weak` (struct)

### Reference_Test_Support

- `Reference.Laws` (enum)

## Laws

- `Reference.Laws.identity(_:)`
- `Reference.Laws.release(_:)`
- `Reference.Laws.retention(_:)`
- `Reference.Laws.transfer(_:)`
- `Reference.Laws.transfer(unchecked:)`
