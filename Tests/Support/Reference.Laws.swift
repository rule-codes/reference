public import Reference

extension Reference {

    @frozen
    public enum Laws {}
}

#if !hasFeature(Embedded)
    extension Reference.Laws {

        @inlinable
        public static func retention<Object: AnyObject & Sendable>(_ make: () -> Object) -> Bool {
            weak var observer: Object?
            let weak: Reference.Weak<Object>
            let unowned: Reference.Unowned<Object>
            let checked: Reference.Unowned<Object>.Sendable.Checked
            let unchecked: Reference.Unowned<Object>.Sendable.Unchecked
            do {
                let owner = make()
                observer = owner
                weak = Reference.Weak(owner)
                unowned = Reference.Unowned(owner)
                checked = Reference.Unowned<Object>.Sendable.Checked(owner)
                unchecked = Reference.Unowned<Object>.Sendable.Unchecked(owner)
                _fixLifetime(owner)
            }
            let dangling = Self.dangling(make)
            return withExtendedLifetime((unowned, checked, unchecked, dangling)) {
                observer == nil && weak.value == nil
            }
        }

        @inlinable
        public static func release<Object: AnyObject & Sendable>(_ make: () -> Object) -> Bool {
            var weak: Reference.Weak<Object>
            let alive: Bool
            do {
                let owner = make()
                weak = Reference.Weak(owner)
                alive = weak.value === owner
                _fixLifetime(owner)
            }
            let released = weak.value == nil && weak.value == nil && Reference.Unowned<Object>(weak) == nil
            let replacement = make()
            weak.value = replacement
            let assigned = weak.value === replacement
            _fixLifetime(replacement)
            return alive && released && assigned
        }

        @inlinable
        public static func identity<Object: AnyObject & Sendable>(_ make: () -> Object) -> Bool {
            let owner = make()
            defer { _fixLifetime(owner) }
            let unowned = Reference.Unowned<Object>(owner)
            return Reference.Weak<Object>(owner).value === owner
                && Reference.Unowned<Object>(Reference.Weak<Object>(owner))?.value === owner
                && Reference.Unowned<Object>.Sendable.Checked(unowned).value === owner
                && Reference.Unowned<Object>.Sendable.Unchecked(unowned).value === owner
                && Reference.Weak<Object>(nil).value == nil
                && Reference.Unowned<Object>(owner).value === owner
                && Reference.Unowned<Object>.Sendable.Checked(owner).value === owner
                && Reference.Unowned<Object>.Sendable.Unchecked(owner).value === owner
        }

        @inlinable
        public static func transfer<Object: AnyObject & Sendable>(_ make: () -> Object) async -> Bool {
            let owner = make()
            defer { _fixLifetime(owner) }
            let reference = Reference.Unowned<Object>.Sendable.Checked(owner)
            let received = await Task.detached { ObjectIdentifier(reference.value) }.value
            return received == ObjectIdentifier(owner)
        }

        @inlinable
        public static func transfer<Object: AnyObject>(unchecked make: () -> Object) async -> Bool {
            let owner = make()
            defer { _fixLifetime(owner) }
            let reference = Reference.Unowned<Object>.Sendable.Unchecked(owner)
            let received = await Task.detached { ObjectIdentifier(reference.value) }.value
            return received == ObjectIdentifier(owner)
        }

        @inlinable
        public static func dangling<Object: AnyObject>(_ make: () -> Object) -> Reference.Unowned<Object> {
            let owner = make()
            let reference = Reference.Unowned(owner)
            _fixLifetime(owner)
            return reference
        }
    }
#endif
