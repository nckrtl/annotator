import Foundation

/// Hosts this helper treats as this machine.
public enum ServiceURL {
    public static func isLoopback(_ host: String) -> Bool {
        host == "localhost" || host == "127.0.0.1" || host == "::1"
    }

    /// An http(s) URL on this machine, with no userinfo, query or fragment.
    /// Used for endpoints that carry a local bearer token.
    public static func loopbackHTTP(_ string: String) -> URL? {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("?"), !trimmed.contains("#"),
            let components = URLComponents(string: trimmed),
            let scheme = components.scheme?.lowercased(), scheme == "http" || scheme == "https",
            components.user == nil, components.password == nil,
            components.query == nil, components.fragment == nil,
            let url = components.url,
            let host = url.host()?.lowercased(), isLoopback(host)
        else { return nil }
        return url
    }
}
