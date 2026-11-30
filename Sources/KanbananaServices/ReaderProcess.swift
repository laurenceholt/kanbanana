import Foundation
import KanbananaCore
import Darwin

package struct ReaderConfiguration: Sendable {
    package var executable: URL
    package var script: URL
    package var days: Int
    package var trackedIDs: [String]
    package var privacy: PrivacyOptions
    package init(executable: URL, script: URL, days: Int, trackedIDs: [String], privacy: PrivacyOptions) {
        self.executable = executable
        self.script = script
        self.days = days
        self.trackedIDs = trackedIDs
        self.privacy = privacy
    }
    package func arguments(for provider: ProviderID, historyID: String? = nil, before: String? = nil) -> [String] {
        var arguments = ["-I", "-B", "-u", script.path, "--provider", provider.rawValue,
                         "--days", String(days), "--parent-pid", String(ProcessInfo.processInfo.processIdentifier)]
        if let historyID {
            arguments += ["--history-id", historyID]
            if let before { arguments += ["--before-request", before] }
        } else {
            arguments += ["--watch"]
            arguments += trackedIDs.filter { $0.hasPrefix(provider.rawValue + ":") }.sorted().flatMap { ["--tracked-id", $0] }
        }
        if let home = privacy.codexHome { arguments += ["--codex-home", home] }
        if let home = privacy.claudeHome { arguments += ["--claude-home", home] }
        return arguments
    }
    package static func installed(days: Int, trackedIDs: [String], privacy: PrivacyOptions) throws -> Self {
        let resources = Bundle.main.resourceURL
        let candidates = [resources?.appendingPathComponent("reader.py"),
            URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Resources/reader.py")]
        guard let script = candidates.compactMap({ $0 }).first(where: { FileManager.default.fileExists(atPath: $0.path) }) else { throw ReaderFailure.missing }
        let python = resources?.appendingPathComponent("Python/bin/python3")
        let bundled = python.flatMap { FileManager.default.isExecutableFile(atPath: $0.path) ? $0 : nil }
        return Self(executable: bundled ?? URL(fileURLWithPath: "/usr/bin/python3"), script: script,
                    days: days, trackedIDs: trackedIDs, privacy: privacy)
    }
}

package protocol ReaderConnection: Sendable {
    var output: AsyncThrowingStream<Data, Error> { get }
    func stop() async
}

/// A narrow Foundation boundary. Launch/cancel is lock-protected; launch errors
/// and pipe reads belong to one dedicated queue. Reads are demand-driven, so a
/// busy consumer applies OS pipe backpressure instead of dropping valid bytes.
/// stop() reaps the child and closes the pipe before a replacement can start.
package final class ProcessReaderConnection: ReaderConnection, @unchecked Sendable {
    package var output: AsyncThrowingStream<Data, Error> {
        AsyncThrowingStream(unfolding: { [self] in
            try await withTaskCancellationHandler {
                try Task.checkCancellation()
                return try await nextChunk()
            } onCancel: { self.cancel() }
        })
    }
    private let process: Process
    private let pipe: Pipe
    private let queue = DispatchQueue(label: "kanbanana.reader.pipe", qos: .utility)
    private let lock = NSLock()
    private let finished = DispatchGroup()
    private var cancelled = false
    private var exited = false
    private let exitMonitor = DispatchSource.makeTimerSource(queue: .global(qos: .utility))
    // Accessed only on queue, after its initial launch operation.
    private var launchError: (any Error)?
    private var closed = false

    // Disabling notifications lets tests exercise the missed-notification path.
    package init(executable: URL, arguments: [String], useTerminationHandler: Bool = true) {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = executable
        process.arguments = arguments
        process.currentDirectoryURL = URL(fileURLWithPath: "/")
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        self.process = process
        self.pipe = pipe
        finished.enter()
        if useTerminationHandler {
            process.terminationHandler = { [weak self] _ in self?.recordExit() }
        }
        // Foundation's waitUntilExit can remain blocked after the OS has already
        // reaped a worker. Neither reconnect nor Quit may depend on that wait.
        // This fallback also handles a lost/delayed termination notification.
        exitMonitor.schedule(deadline: .now() + 1, repeating: 1)
        exitMonitor.setEventHandler { [weak self] in self?.checkForExit() }
        exitMonitor.resume()
        queue.async { [self] in
            do {
                try lock.withLock {
                    guard !cancelled else { throw CancellationError() }
                    try process.run()
                }
            } catch {
                launchError = error
                recordExit()
            }
        }
    }

    private func recordExit() {
        let first = lock.withLock {
            guard !exited else { return false }
            exited = true
            return true
        }
        if first {
            exitMonitor.cancel()
            finished.leave()
        }
    }

    private func checkForExit() {
        let gone = lock.withLock {
            guard !exited else { return false }
            // PID is zero until launch. Never interpret that as a process to kill.
            let pid = process.processIdentifier
            guard pid > 0 else { return false }
            return !process.isRunning || (kill(pid, 0) == -1 && errno == ESRCH)
        }
        if gone { recordExit() }
    }

    private func nextChunk() async throws -> Data? {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { [self] in
                if closed { continuation.resume(returning: nil); return }
                if let launchError { continuation.resume(throwing: launchError); return }
                let data = pipe.fileHandleForReading.availableData
                continuation.resume(returning: data.isEmpty ? nil : data)
            }
        }
    }

    private func cancel() {
        lock.withLock {
            cancelled = true
            if !exited && process.isRunning {
                let pid = process.processIdentifier
                if pid > 0 && !(kill(pid, 0) == -1 && errno == ESRCH) { process.terminate() }
            }
        }
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.5) { [self] in
            lock.withLock {
                if !exited && process.isRunning && process.processIdentifier > 0 { _ = kill(process.processIdentifier, SIGKILL) }
            }
        }
    }
    package func stop() async {
        cancel()
        await withCheckedContinuation { continuation in
            finished.notify(queue: queue) { [self] in
                if !closed {
                    try? pipe.fileHandleForReading.close()
                    try? pipe.fileHandleForWriting.close()
                    closed = true
                }
                continuation.resume()
            }
        }
    }
}
