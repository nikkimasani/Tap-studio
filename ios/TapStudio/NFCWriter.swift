import CoreNFC

final class NFCWriter: NSObject, NFCNDEFReaderSessionDelegate, ObservableObject {
    private var session: NFCNDEFReaderSession?
    private var url: URL?
    private var done: ((Result<Void, Error>) -> Void)?

    static var available: Bool { NFCNDEFReaderSession.readingAvailable }

    func write(_ url: URL, completion: @escaping (Result<Void, Error>) -> Void) {
        self.url = url; self.done = completion
        session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
        session?.alertMessage = "Hold the top of your iPhone near the tag."
        session?.begin()
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        let code = (error as? NFCReaderError)?.code
        if code == .readerSessionInvalidationErrorFirstNDEFTagRead || code == .readerSessionInvalidationErrorUserCanceled { return }
        DispatchQueue.main.async { self.done?(.failure(error)); self.done = nil }
    }
    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {}

    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        guard let tag = tags.first, let url = url else { return }
        session.connect(to: tag) { error in
            if let error = error { session.invalidate(errorMessage: error.localizedDescription); return }
            tag.queryNDEFStatus { status, capacity, error in
                guard error == nil, status == .readWrite else { session.invalidate(errorMessage: "This tag is read-only."); return }
                guard let payload = NFCNDEFPayload.wellKnownTypePayload(withURL: url) else { session.invalidate(errorMessage: "Bad link."); return }
                let msg = NFCNDEFMessage(records: [payload])
                guard msg.length <= capacity else { session.invalidate(errorMessage: "Too big for this tag (\(msg.length)/\(capacity) bytes)."); return }
                tag.writeNDEF(msg) { error in
                    if let error = error { session.invalidate(errorMessage: error.localizedDescription); return }
                    session.alertMessage = "Written."
                    session.invalidate()
                    DispatchQueue.main.async { self.done?(.success(())); self.done = nil }
                }
            }
        }
    }
}
