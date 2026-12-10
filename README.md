# reference

Use this package to hold a class instance without keeping it alive, for example a back-pointer to a parent or delegate, or to carry a value across a concurrency boundary through an explicit, greppable assertion of sendability.

Class: atom.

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
- `Reference.Sendability` (enum)
- `Reference.Sendability.Unchecked` (struct)
- `Reference.Unowned` (struct)
- `Reference.Unowned.Sendable` (enum)
- `Reference.Unowned.Sendable.Checked` (struct)
- `Reference.Unowned.Sendable.Unchecked` (struct)
- `Reference.Weak` (struct)

## Laws

- `Reference.Laws.identity(_:)`
- `Reference.Laws.release(_:)`
- `Reference.Laws.retention(_:)`
- `Reference.Laws.transfer(_:)`
- `Reference.Laws.transfer(unchecked:)`
