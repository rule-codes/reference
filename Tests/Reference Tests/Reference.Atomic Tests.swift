#if (_pointerBitWidth(_64) && _hasAtomicBitWidth(_128)) || (_pointerBitWidth(_32) && _hasAtomicBitWidth(_64))
    import Reference
    import Synchronization
    import Testing

    @Suite
    struct `Reference.Atomic Tests` {}

    extension `Reference.Atomic Tests` {
        final class Ledger: Sendable {
            let made = Atomic<Int>(0)
            let destroyed = Atomic<Int>(0)

            func node() -> Node {
                made.wrappingAdd(1, ordering: .relaxed)
                return Node(ledger: self)
            }

            var alive: Int { made.load(ordering: .relaxed) - destroyed.load(ordering: .relaxed) }
        }

        final class Node: Sendable {
            let ledger: Ledger
            let deaths = Atomic<Int>(0)
            init(ledger: Ledger) { self.ledger = ledger }

            deinit {
                precondition(deaths.wrappingAdd(1, ordering: .relaxed).oldValue == 0, "destroyed twice")
                ledger.destroyed.wrappingAdd(1, ordering: .relaxed)
            }
        }

        @Test
        func `gives back what was stored and releases what it replaces`() {
            let ledger = Ledger()
            do {
                let cell = Reference.Atomic<Node>(nil)
                #expect(cell.load() == nil)
                #expect(cell.exchange(ledger.node()) == nil)
                #expect(cell.load() != nil)
                #expect(ledger.alive == 1)
                cell.store(ledger.node())
                #expect(ledger.alive == 1)
                #expect(cell.exchange(nil) != nil)
                #expect(ledger.alive == 0)
                cell.store(ledger.node())
                #expect(ledger.alive == 1)
            }
            #expect(ledger.alive == 0)
        }

        @Test
        func `holds an instance of a class that is not Sendable`() {
            final class Count { var value = 1 }
            let count = Count()
            let cell = Reference.Atomic(count)
            #expect(cell.load() === count)
            let any = Reference.Atomic<AnyObject>(count)
            #expect(any.exchange(nil) === count)
            #expect(any.load() == nil)
        }

        @Test
        func `holds the same instance stored again over itself`() {
            let ledger = Ledger()
            do {
                let node = ledger.node()
                let cell = Reference.Atomic(node)
                cell.store(node)
                #expect(cell.exchange(node) === node)
                #expect(cell.exchange(node, expecting: node).exchanged)
                #expect(cell.load() === node)
            }
            #expect(ledger.alive == 0)
        }

        @Test
        func `exchanges when the instance is the expected one`() {
            let ledger = Ledger()
            do {
                let first = ledger.node()
                let second = ledger.node()
                let cell = Reference.Atomic<Node>(nil)
                let filled = cell.exchange(first, expecting: nil)
                #expect(filled.exchanged && filled.original == nil)
                let replaced = cell.exchange(second, expecting: first)
                #expect(replaced.exchanged && replaced.original === first)
                let emptied = cell.exchange(nil, expecting: second)
                #expect(emptied.exchanged && emptied.original === second)
                #expect(cell.load() == nil)
            }
            #expect(ledger.alive == 0)
        }

        @Test
        func `gives the present instance when an exchange fails`() {
            let ledger = Ledger()
            do {
                let present = ledger.node()
                let other = ledger.node()
                let cell = Reference.Atomic(present)
                let wrong = cell.exchange(ledger.node(), expecting: other)
                #expect(!wrong.exchanged && wrong.original === present)
                let none = cell.exchange(ledger.node(), expecting: nil)
                #expect(!none.exchanged && none.original === present)
                #expect(cell.load() === present)
                cell.store(nil)
                let empty = cell.exchange(ledger.node(), expecting: other)
                #expect(!empty.exchanged && empty.original == nil)
            }
            #expect(ledger.alive == 0)
        }

        @Test(arguments: 0..<50)
        func `destroys every instance once while threads read and replace it`(_ round: Int) async {
            let ledger = Ledger()
            do {
                let cell = Box(ledger.node())
                await withTaskGroup(of: Void.self) { group in
                    for worker in 0..<8 {
                        group.addTask {
                            for step in 0..<500 {
                                switch worker.isMultiple(of: 2) ? 0 : 1 + (step + round) % 4 {
                                case 0:
                                    if let node = cell.value.load() {
                                        precondition(node.deaths.load(ordering: .relaxed) == 0, "read a destroyed instance")
                                    }

                                case 1: cell.value.store(ledger.node())
                                case 2: _ = cell.value.exchange(step.isMultiple(of: 3) ? nil : ledger.node())

                                case 3:
                                    let present = cell.value.load()
                                    _ = cell.value.exchange(ledger.node(), expecting: present)

                                default:
                                    let present = cell.value.load()
                                    _ = cell.value.exchange(present, expecting: present)
                                }
                            }
                        }
                    }
                }
                #expect(ledger.alive == (cell.value.load() == nil ? 0 : 1))
            }
            #expect(ledger.alive == 0)
        }

        final class Box: Sendable {
            let value: Reference.Atomic<Node>
            init(_ node: Node?) { self.value = Reference.Atomic(node) }
        }
    }
#endif
