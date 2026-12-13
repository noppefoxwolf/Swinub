import Foundation
import HTTPTypes

//https://docs.joinmastodon.org/methods/statuses/#create
/// Creates a status.
///
/// Known constraint: there is no way to send an `Idempotency-Key` header
/// (endpoints cannot add arbitrary headers), so retrying a request whose
/// response was lost can post twice. See "Known limitations" in the README.
public struct PostV1Statuses: HTTPEndpointRequest, Sendable {
    public typealias Response = Status

    public enum QuoteReference: Sendable {
        // fedibird extension
        case fedibird(Status.ID)
        // Mastodon 4.5+
        case mastodon(Status.ID)
    }

    public struct Parameters: Sendable {
        public init() {}
        public var status: String = ""
        public var visibility: StatusVisibility? = nil
        public var inReplyToID: Status.ID? = nil
        public var mediaIDs: [MediaAttachment.ID]? = nil
        public var sensitive: Bool = false
        public var spoilerText: String? = nil
        public var pollOptions: [String]? = nil
        public var pollExpiresIn: Int? = nil
        /// Whether voters may select multiple poll options.
        public var pollMultiple: Bool = false
        public var language: Locale.Language? = nil
        public var quote: QuoteReference? = nil
        public var quoteApprovalPolicy: QuoteApprovalPolicy? = nil
    }

    public init(parameters: Parameters, authorization: Authorization) {
        self.authorization = authorization
        self._parameters = parameters
    }
    public let authorization: Authorization
    let _parameters: Parameters
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/statuses" }
    public var body: EndpointRequestBody? {
        .jsonObject(_parameters.makeJSONBody())
    }
}

extension PostV1Statuses.Parameters {
    func makeJSONBody() -> [String: Any] {
        var body: [String: Any] = [:]
        body["status"] = status
        if let value = visibility?.rawValue {
            body["visibility"] = value
        }
        if let value = inReplyToID?.rawValue {
            body["in_reply_to_id"] = value
        }
        if let value = mediaIDs?.map(\.rawValue), !value.isEmpty {
            body["media_ids"] = value
        }
        body["sensitive"] = sensitive
        if let value = spoilerText {
            body["spoiler_text"] = value
        }
        if let value = pollParameters {
            body["poll"] = value
        }
        if let value = language?.languageCode?.identifier {
            body["language"] = value
        }
        if let quote {
            switch quote {
            case .fedibird(let id):
                body["quote_id"] = id.rawValue
            case .mastodon(let id):
                body["quoted_status_id"] = id.rawValue
            }
        }
        if let value = quoteApprovalPolicy {
            body["quote_approval_policy"] = value.rawValue
        }
        return body
    }

    var pollParameters: [String: Any]? {
        guard let pollOptions else { return nil }
        guard let expiresIn = pollExpiresIn else { return nil }
        return [
            "options": pollOptions.filter({ !$0.isEmpty }),
            "expires_in": expiresIn,
            "multiple": pollMultiple,
        ]
    }
}
