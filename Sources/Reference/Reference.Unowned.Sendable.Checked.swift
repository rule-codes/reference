#if !hasFeature(Embedded)
    extension Reference.Unowned.Sendable {

        @frozen

        public struct Checked where Object: Swift::Sendable {

            public unowned let value: Object

            @inlinable
            public init(_ value: Object) {
                self.value = value
            }
        }
    }
    extension Reference.Unowned.Sendable.Checked {
        @inlinable
        public init(_ reference: Reference.Unowned<Object>) {
            self.init(reference.value)
        }
    }
#endif
