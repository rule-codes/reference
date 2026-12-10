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
#endif
