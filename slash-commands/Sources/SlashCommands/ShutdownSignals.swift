import Darwin
import Dispatch

func withShutdownSignals(_ operation: @escaping @Sendable () async throws -> Void) async throws {
    let (signals, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
    let sources = [SIGINT, SIGTERM].map { number in
        signal(number, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: number, queue: .global())
        source.setEventHandler { continuation.yield(()) }
        source.activate()
        return source
    }
    defer {
        for source in sources { source.cancel() }
        continuation.finish()
        signal(SIGINT, SIG_DFL)
        signal(SIGTERM, SIG_DFL)
    }

    try await withThrowingTaskGroup(of: Void.self) { tasks in
        tasks.addTask(operation: operation)
        tasks.addTask {
            var iterator = signals.makeAsyncIterator()
            _ = await iterator.next()
        }
        defer { tasks.cancelAll() }
        _ = try await tasks.next()
    }
}
