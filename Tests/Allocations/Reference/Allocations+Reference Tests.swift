#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Reference
    import Testing

    extension Allocations {
        final class Object: Sendable {}

        static let object = Object()

        @Test
        func `Reference.Unowned.init(_: Object)`() {
            Self.record("Reference.Unowned.init(_: Object)", expected: 0) {
                Benchmark.consume(Reference.Unowned(Self.object))
            }
        }

        @Test
        func `Reference.Weak.init(_:)`() {
            Self.record("Reference.Weak.init(_:)", expected: 0) {
                Benchmark.consume(Reference.Weak(Self.object))
            }
        }
        @Test
        func `Reference.Unowned.init(_: Reference.Weak<Object>)`() {
            let weak = Reference.Weak(Self.object)
            Self.record("Reference.Unowned.init(_: Reference.Weak<Object>)", expected: 0) {
                Benchmark.consume(Reference.Unowned<Object>(weak))
            }
        }

        @Test
        func `Reference.Atomic.init(_:)`() {
            Self.record("Reference.Atomic.init(_:)", expected: 0) {
                let cell = Reference.Atomic(Self.object)
                Benchmark.consume(cell.load())
            }
        }

        @Test
        func `Reference.Atomic.load()`() {
            let cell = Reference.Atomic(Self.object)
            Self.record("Reference.Atomic.load()", expected: 0) {
                Benchmark.consume(cell.load())
            }
        }

        @Test
        func `Reference.Atomic.store(_:)`() {
            let cell = Reference.Atomic(Self.object)
            Self.record("Reference.Atomic.store(_:)", expected: 0) {
                Benchmark.consume(cell.store(Self.object))
            }
        }

        @Test
        func `Reference.Atomic.exchange(_:)`() {
            let cell = Reference.Atomic(Self.object)
            Self.record("Reference.Atomic.exchange(_:)", expected: 0) {
                Benchmark.consume(cell.exchange(Self.object))
            }
        }

        @Test
        func `Reference.Atomic.exchange(_:expecting:)`() {
            let cell = Reference.Atomic(Self.object)
            Self.record("Reference.Atomic.exchange(_:expecting:)", expected: 0) {
                Benchmark.consume(cell.exchange(Self.object, expecting: Self.object).original)
            }
        }
    }
#endif
