//
//  SyncError.swift
//  Elmsprout
//
//  HTTP-status classification for retry decisions. We never blindly retry —
//  4xx (bad request) wastes battery and trips rate limits, 401 means the session
//  is dead and the user needs to re-auth.
//

import Foundation
import Supabase

enum SyncRetryDecision {
    case drop          // permanent — log and forget
    case requireAuth   // 401 — pause queue, session is invalid
    case retry         // 5xx, timeout, network down — backoff and try again
}

enum SyncErrorClassifier {
    /// Classify any error from a PostgREST/Supabase call into a retry decision.
    static func classify(_ error: Error) -> SyncRetryDecision {
        // PostgrestError surfaces HTTP status when available.
        if let pg = error as? PostgrestError, let code = pg.code, let status = Int(code) {
            return classify(status: status)
        }

        // URLError covers network-level failures (no connection, timeout, etc.).
        if let urlErr = error as? URLError {
            switch urlErr.code {
            case .notConnectedToInternet, .networkConnectionLost,
                 .timedOut, .cannotConnectToHost, .dnsLookupFailed,
                 .cannotFindHost, .resourceUnavailable:
                return .retry
            default:
                return .drop
            }
        }

        // Anything else (decoding error, programming bug) — drop. Retrying won't help.
        return .drop
    }

    private static func classify(status: Int) -> SyncRetryDecision {
        switch status {
        case 401:           return .requireAuth
        case 408, 429:      return .retry        // timeout / rate-limited
        case 500...599:     return .retry
        case 400...499:     return .drop         // bad request, won't succeed on retry
        default:            return .drop
        }
    }
}
