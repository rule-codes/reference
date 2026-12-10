#if !hasFeature(Embedded)
    extension Reference.Unowned.Sendable {

        @frozen
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: `Object` is not constrained to `Sendable`, so plain `Sendable` does not compile; the caller asserts that the transfer is safe, and `Reference.Laws` state that the type adds no synchronisation.
        public struct Unchecked: @unchecked Swift::Sendable {

            public unowned let value: Object

            @inlinable
            public init(_ value: Object) {
                self.value = value
            }
        }
    }
#endif
