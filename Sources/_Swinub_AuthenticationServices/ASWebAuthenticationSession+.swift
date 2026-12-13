import AuthenticationServices
import Foundation

extension ASWebAuthenticationSession {
    /// Runs a web authentication session and returns the callback URL.
    ///
    /// Cancelling the surrounding task cancels the session, which makes
    /// this throw the session's cancellation error.
    @MainActor
    public static func authenticate(
        url: URL,
        callbackURLScheme: String,
        presentationContextProvider: (any ASWebAuthenticationPresentationContextProviding)? = nil
    ) async throws -> URL {
        let state = AuthenticationState()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                state.begin(continuation: continuation)
                let session = ASWebAuthenticationSession(
                    url: url,
                    callbackURLScheme: callbackURLScheme,
                    completionHandler: { callbackURL, error in
                        if let callbackURL {
                            state.finish(returning: callbackURL)
                        } else {
                            state.finish(
                                throwing: error
                                    ?? ASWebAuthenticationSessionError(.canceledLogin)
                            )
                        }
                    }
                )
                session.presentationContextProvider = presentationContextProvider
                state.attach(session)
            }
        } onCancel: {
            state.cancel()
        }
    }
}

/// Holds the session and continuation for one `authenticate` call.
///
/// The completion handler, task cancellation, and session start can race,
/// so every transition goes through a lock and the continuation resumes
/// at most once. Cancelling before the session exists is remembered and
/// applied as soon as it is attached.
private final class AuthenticationState: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<URL, any Error>?
    private var session: ASWebAuthenticationSession?
    private var isCancelled = false
    private var isFinished = false

    func begin(continuation: CheckedContinuation<URL, any Error>) {
        lock.lock()
        self.continuation = continuation
        let cancelled = isCancelled
        lock.unlock()
        if cancelled {
            finish(throwing: CancellationError())
        }
    }

    // Called synchronously from the @MainActor `authenticate` before it
    // suspends, so the session starts on the main actor.
    func attach(_ session: ASWebAuthenticationSession) {
        lock.lock()
        self.session = session
        let cancelled = isCancelled || isFinished
        lock.unlock()
        if cancelled {
            session.cancel()
            return
        }
        if !session.start() {
            finish(
                throwing: ASWebAuthenticationSessionError(.presentationContextNotProvided)
            )
        }
    }

    func cancel() {
        lock.lock()
        isCancelled = true
        let session = self.session
        lock.unlock()
        // Cancelling makes the completion handler run with a
        // cancellation error, which resumes the continuation. If the
        // session does not exist yet, `begin`/`attach` observe the flag.
        session?.cancel()
    }

    func finish(returning url: URL) {
        resume { $0.resume(returning: url) }
    }

    func finish(throwing error: any Error) {
        resume { $0.resume(throwing: error) }
    }

    private func resume(_ body: (CheckedContinuation<URL, any Error>) -> Void) {
        lock.lock()
        guard !isFinished, let continuation else {
            lock.unlock()
            return
        }
        isFinished = true
        self.continuation = nil
        lock.unlock()
        body(continuation)
    }
}
