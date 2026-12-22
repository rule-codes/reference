#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Reference
    import Testing

    extension Allocations {
        final class Object: Sendable {}

        static let object = Object()

        @Test
        func `Reference.Unowned.init(_:)`() {
            Self.record("Reference.Unowned.init(_:)", expected: 0) {
                Benchmark.consume(Reference.Unowned(Self.object))
            }
        }

        @Test
        func `Reference.Unowned.Sendable.Checked.init(_:)`() {
            Self.record("Reference.Unowned.Sendable.Checked.init(_:)", expected: 0) {
                Benchmark.consume(Reference.Unowned<Object>.Sendable.Checked(Self.object))
            }
        }

        @Test
        func `Reference.Unowned.Sendable.Unchecked.init(_:)`() {
            Self.record("Reference.Unowned.Sendable.Unchecked.init(_:)", expected: 0) {
                Benchmark.consume(Reference.Unowned<Object>.Sendable.Unchecked(Self.object))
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
        func `Reference.Unowned.Sendable.Checked.init(_: Reference.Unowned<Object>)`() {
            let unowned = Reference.Unowned(Self.object)
            Self.record("Reference.Unowned.Sendable.Checked.init(_: Reference.Unowned<Object>)", expected: 0) {
                Benchmark.consume(Reference.Unowned<Object>.Sendable.Checked(unowned))
            }
        }

        @Test
        func `Reference.Unowned.Sendable.Unchecked.init(_: Reference.Unowned<Object>)`() {
            let unowned = Reference.Unowned(Self.object)
            Self.record("Reference.Unowned.Sendable.Unchecked.init(_: Reference.Unowned<Object>)", expected: 0) {
                Benchmark.consume(Reference.Unowned<Object>.Sendable.Unchecked(unowned))
            }
        }
    }
#endif
