import Foundation

/// Implemented by the auth layer. Called by `APIClient` when a request hits 401.
///
/// Should refresh the access token (and persist new tokens to the shared
/// `TokenStore`), returning `true` on success and `false` on failure
/// (e.g. refresh token also expired). APIClient retries the original request
/// once with the new token if `refresh()` returns `true`.
public protocol AuthRefreshing: Sendable, AnyObject {
    func refresh() async -> Bool
}
