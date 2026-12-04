extension Reference.Sendability {

    public struct Unchecked<Value: ~Copyable>: ~Copyable {

        public let value: Value

        @inlinable
        public init(__unchecked value: consuming Value) {
            self.value = value
        }
    }
}

// swift-linter:disable:next unchecked sendable without reason
// REASON: `Value` is not constrained to `Sendable`, so plain `Sendable` does not compile; the conformance is the caller's assertion, made at each `init(__unchecked:)` call site, and the README's laws state that it adds no synchronisation.
// swift-linter:disable:next unconditional unchecked sendable
// REASON: letting a non-`Sendable` `Value` cross threads is the purpose of this type; a `where Value: Sendable` condition would make it plain `Sendable` and remove the escape hatch.
extension Reference.Sendability.Unchecked: @unchecked Swift::Sendable where Value: ~Copyable {}
