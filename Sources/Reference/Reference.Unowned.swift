#if !hasFeature(Embedded)
    extension Reference {

        @frozen

        public struct Unowned<Object: AnyObject> {

            public unowned let value: Object

            @inlinable
            public init(_ value: Object) {
                self.value = value
            }
        }
    }

    extension Reference.Unowned {
        @inlinable
        public init?(_ reference: Reference.Weak<Object>) where Object: Swift::Sendable {
            guard let value = reference.value else { return nil }
            self.init(value)
        }
    }

    extension Reference.Unowned: Swift::Sendable where Object: Swift::Sendable {}
#endif
