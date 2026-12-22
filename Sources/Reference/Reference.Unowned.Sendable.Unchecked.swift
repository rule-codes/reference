#if !hasFeature(Embedded)
    extension Reference.Unowned.Sendable {

        @frozen
        // SAFETY: `Object` is not constrained to `Sendable`, so plain `Sendable` does not compile; the caller asserts that the transfer is safe, and `Reference.Laws` state that the type adds no synchronisation.
        public struct Unchecked: @unchecked Swift::Sendable {

            public unowned let value: Object

            @inlinable
            public init(_ value: Object) {
                self.value = value
            }
        }
    }
    extension Reference.Unowned.Sendable.Unchecked {
        @inlinable
        public init(_ reference: Reference.Unowned<Object>) {
            self.init(reference.value)
        }
    }
#endif
