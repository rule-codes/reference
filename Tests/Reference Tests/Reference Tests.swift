import Reference_Test_Support
import Testing

enum `Reference Tests` {}

extension `Reference Tests` {
    @Suite(.timeLimit(.minutes(1)))
    struct `Every reference keeps the laws of Reference` {}

    final class Node: Sendable {
        let id: Int
        init(id: Int) { self.id = id }
    }

    final class Counter {
        var count = 0
    }
}

extension `Reference Tests`.`Every reference keeps the laws of Reference` {
    typealias Node = `Reference Tests`.Node
    typealias Counter = `Reference Tests`.Counter

    @Test
    func `no wrapper retains its object`() {
        #expect(Reference.Laws.retention { Node(id: 1) })
    }

    @Test
    func `a weak reference reads nil once its object is released and stays nil until assigned`() {
        #expect(Reference.Laws.release { Node(id: 2) })
    }

    @Test
    func `every wrapper reads the object it was made with while that object lives`() {
        #expect(Reference.Laws.identity { Node(id: 3) })
    }

    @Test
    func `sendable unowned references cross tasks while a strong owner remains alive`() async {
        #expect(await Reference.Laws.transfer { Node(id: 4) })
        #expect(await Reference.Laws.transfer(unchecked: { Counter() }))
    }

    @Test
    func `reading an unowned reference after its object is released traps`() async {
        await #expect(processExitsWith: .failure) {
            let reference = Reference.Laws.dangling { `Reference Tests`.Node(id: 5) }
            _ = reference.value.id
        }
    }
}
