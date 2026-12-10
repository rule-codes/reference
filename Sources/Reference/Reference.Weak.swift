#if !hasFeature(Embedded)
    extension Reference {

        @frozen

        public struct Weak<Object: AnyObject>: Sendable where Object: Sendable {

            public weak var value: Object?

            @inlinable
            public init(_ value: Object?) {
                self.value = value
            }
        }
    }
#endif
