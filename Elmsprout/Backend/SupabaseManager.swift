//
//  SupabaseManager.swift
//  Elmsprout
//
//  Single shared Supabase client. The SDK persists the session in Keychain by
//  default, so app restarts don't sign the user out.
//
//  Custom date decoder is REQUIRED — Postgres `timestamptz` returns ISO8601
//  with 6 fractional digits (microseconds), and Swift's `ISO8601DateFormatter`
//  with `.withFractionalSeconds` only parses exactly 3. Using a DateFormatter
//  array with descending precision is the standard workaround.
//

import Foundation
import Supabase

enum SupabaseManager {
    static let shared: SupabaseClient = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(Self.encodeFormatter.string(from: date))
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)
            // Try ISO8601DateFormatter first — handles both 'Z' suffix and
            // +HH:MM offsets natively. DateFormatter array catches the
            // 6-digit microseconds case ISO8601DateFormatter can't parse.
            if let date = Self.iso8601Parser.date(from: raw) { return date }
            if let date = Self.iso8601PlainParser.date(from: raw) { return date }
            for parser in Self.decodeParsers {
                if let date = parser.date(from: raw) { return date }
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unrecognized date format: \(raw)"
            )
        }

        let options = SupabaseClientOptions(
            db: .init(encoder: encoder, decoder: decoder)
        )

        return SupabaseClient(
            supabaseURL: URL(string: SupabaseConfig.url)!,
            supabaseKey: SupabaseConfig.publishableKey,
            options: options
        )
    }()

    // MARK: - Date formatters

    /// Handles `Z` suffix, +/-HH:MM offsets, optional fractional seconds (up
    /// to 3 digits). First line of defense — catches typical SDK/web client
    /// output that uses `Z`.
    private static let iso8601Parser: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    /// Same as above without fractional seconds — Postgres sometimes returns
    /// whole-second timestamps.
    private static let iso8601PlainParser: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Try the most-precise format first; fall through to less-precise variants.
    /// Covers Postgres timestamptz (6 fractional digits) — ISO8601DateFormatter
    /// only handles 3 digits, so the DateFormatter array catches microseconds.
    private static let decodeParsers: [DateFormatter] = {
        let formats = [
            "yyyy-MM-dd'T'HH:mm:ss.SSSSSSXXXXX",
            "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX",
            "yyyy-MM-dd'T'HH:mm:ssXXXXX"
        ]
        return formats.map { fmt in
            let f = DateFormatter()
            f.locale = Locale(identifier: "en_US_POSIX")
            f.timeZone = TimeZone(secondsFromGMT: 0)
            f.dateFormat = fmt
            return f
        }
    }()

    /// Encoder uses 3-digit fractional seconds — Postgres accepts and rounds.
    private static let encodeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX"
        return f
    }()
}
