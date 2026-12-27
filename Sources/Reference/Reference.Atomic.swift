#if (_pointerBitWidth(_64) && _hasAtomicBitWidth(_128)) || (_pointerBitWidth(_32) && _hasAtomicBitWidth(_64))
    public import Synchronization

    extension Reference {
        @frozen
        // SAFETY: Open borrows of an instance equal the count beside its address plus the borrows that a swap took
        // over and that are not yet settled. A writer retains once for each of those before it swaps, so a reader
        // that has not retained yet finds the instance alive: the cell holds it, or such a reference does.
        public struct Atomic<Object: AnyObject>: ~Copyable {
            @usableFromInline
            let pair: Synchronization.Atomic<WordPair>

            @inlinable
            public init(_ value: Object?) {
                self.pair = Synchronization.Atomic(WordPair(first: Self.retained(value), second: 0))
            }

            @inlinable
            deinit {
                _ = Self.consumed(pair.load(ordering: .acquiring).first)
            }
        }
    }

    extension Reference.Atomic: Sendable where Object: Sendable {}

    extension Reference.Atomic {
        @inlinable
        public func load() -> Object? {
            let address = borrow()
            guard address != 0 else { return nil }
            settle(address)
            return Self.consumed(address)
        }

        @inlinable
        public func store(_ value: Object?) {
            _ = exchange(value)
        }

        @inlinable
        public func exchange(_ value: Object?) -> Object? {
            let desired = Self.retained(value)
            while true {
                let present = borrow()
                if swap(present, for: desired) { return Self.consumed(present) }
            }
        }

        @inlinable
        public func exchange(
            _ value: Object?,
            expecting expected: Object?
        ) -> (exchanged: Bool, original: Object?) {
            let replacement = Self.retained(value)
            return withExtendedLifetime(expected) {
                let wanted = Self.unretained(expected)
                while true {
                    let present = borrow()
                    guard present == wanted else {
                        if present != 0 { settle(present) }
                        _ = Self.consumed(replacement)
                        return (false, Self.consumed(present))
                    }
                    if swap(present, for: replacement) { return (true, Self.consumed(present)) }
                }
            }
        }
    }

    extension Reference.Atomic {
        @usableFromInline
        func borrow() -> UInt {
            var current = pair.load(ordering: .acquiring)
            while current.first != 0 {
                let result = pair.compareExchange(
                    expected: current,
                    desired: WordPair(first: current.first, second: current.second + 1),
                    successOrdering: .acquiring,
                    failureOrdering: .acquiring
                )
                if result.exchanged {
                    Self.retain(current.first)
                    return current.first
                }
                current = result.original
            }
            return 0
        }

        @usableFromInline
        func settle(_ address: UInt) {
            var current = pair.load(ordering: .acquiring)
            while current.first == address && current.second != 0 {
                let result = pair.compareExchange(
                    expected: current,
                    desired: WordPair(first: address, second: current.second - 1),
                    successOrdering: .releasing,
                    failureOrdering: .acquiring
                )
                if result.exchanged { return }
                current = result.original
            }
            Self.release(address)
        }

        @usableFromInline
        func swap(_ present: UInt, for replacement: UInt) -> Bool {
            var current = pair.load(ordering: .relaxed)
            var handed: UInt = 0
            var swapped = false
            while !swapped && current.first == present {
                while handed < current.second {
                    Self.retain(present)
                    handed += 1
                }
                while handed > current.second {
                    Self.release(present)
                    handed -= 1
                }
                let result = pair.compareExchange(
                    expected: current,
                    desired: WordPair(first: replacement, second: 0),
                    successOrdering: .acquiringAndReleasing,
                    failureOrdering: .relaxed
                )
                swapped = result.exchanged
                current = result.original
            }
            if !swapped {
                while handed > 0 {
                    Self.release(present)
                    handed -= 1
                }
            }
            if present != 0 {
                settle(present)
                Self.release(present)
            }
            return swapped
        }
    }

    extension Reference.Atomic {
        @inlinable
        static func address(_ reference: Unmanaged<Object>) -> UInt {
            UInt(bitPattern: unsafe reference.toOpaque())
        }

        @inlinable
        static func reference(_ address: UInt) -> Unmanaged<Object>? {
            guard let pointer = unsafe UnsafeRawPointer(bitPattern: address) else { return nil }
            return unsafe Unmanaged.fromOpaque(pointer)
        }

        @inlinable
        static func retained(_ value: Object?) -> UInt {
            guard let value else { return 0 }
            return unsafe address(Unmanaged.passRetained(value))
        }

        @inlinable
        static func unretained(_ value: Object?) -> UInt {
            guard let value else { return 0 }
            return unsafe address(Unmanaged.passUnretained(value))
        }

        @inlinable
        static func retain(_ address: UInt) {
            _ = unsafe reference(address)?.retain()
        }

        @inlinable
        static func release(_ address: UInt) {
            unsafe reference(address)?.release()
        }

        @inlinable
        static func consumed(_ address: UInt) -> Object? {
            unsafe reference(address)?.takeRetainedValue()
        }
    }
#endif
